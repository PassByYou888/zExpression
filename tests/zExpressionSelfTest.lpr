program zExpressionSelfTest;
{$mode delphi}
{$H+}

uses
  SysUtils, Variants, Classes,
  Z.Core, Z.Status, Z.Parsing, Z.OpCode, Z.Expression, Z.Expression.Sequence;

type
  TTestRuntime = class(TOpCustomRunTime)
  private
    FX, FY: Double;
  public
    constructor Create;
    function op_x(var OP_Param: TOpParam): Variant;
    function op_y(var OP_Param: TOpParam): Variant;
    function op_double(var OP_Param: TOpParam): Variant;
    function op_sum(var OP_Param: TOpParam): Variant;
    property X: Double read FX write FX;
    property Y: Double read FY write FY;
  end;

  TTestSequenceRuntime = class(TExpression_Sequence_RunTime)
  public
    procedure Say(const S: string);
    function op_Stage(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    function op_Delay(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    function op_Done(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    procedure Reg_RunTime; override;
  end;

  TTestSequenceHost = class
  public
    Finished: Boolean;
    procedure DoDone(Sender: TExpression_Sequence);
  end;

  TTestWait = record
    NL: TOpCode_NonLinear;
    Ticks: Integer;
    RV: Variant;
  end;
  PTestWait = ^TTestWait;

  TTestAsyncScheduler = class;
  TTestAsyncRuntime = class(TOpCustomRunTime)
  public
    Scheduler: TTestAsyncScheduler;
    constructor Create(AScheduler: TTestAsyncScheduler);
    function op_Yield(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
  end;

  TTestAsyncScheduler = class
  public
    Items: TList;
    Completed: Integer;
    Matches: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Tick;
    procedure OnJobDone(Sender: TOpCode_NonLinear);
  end;

var
  Passed, Failed: Integer;
  GLog: TStringList;

procedure Check(const Name: string; Cond: Boolean);
begin
  if Cond then
    Inc(Passed)
  else
  begin
    Inc(Failed);
    WriteLn('FAIL: ', Name);
  end;
end;

procedure CheckNum(const Name: string; const V: Variant; Expected: Double);
var
  D: Double;
begin
  if VarIsNull(V) or VarIsEmpty(V) then
    Check(Name, False)
  else
  begin
    D := Double(V);
    Check(Name, Abs(D - Expected) < 0.0001);
  end;
end;

procedure CheckStr(const Name, Actual, Expected: string);
begin
  if Actual <> Expected then
    WriteLn('  expected [', Expected, '] got [', Actual, ']');
  Check(Name, Actual = Expected);
end;

constructor TTestRuntime.Create;
begin
  inherited Create;
  FX := 10;
  FY := 10;
  RegOpM('x', op_x);
  RegOpM('y', op_y);
  RegOpM('double', op_double);
  RegOpM('sum', op_sum);
end;

function TTestRuntime.op_x(var OP_Param: TOpParam): Variant;
begin
  Result := FX;
end;

function TTestRuntime.op_y(var OP_Param: TOpParam): Variant;
begin
  Result := FY;
end;

function TTestRuntime.op_double(var OP_Param: TOpParam): Variant;
begin
  Result := Double(OP_Param[0]) * 2;
end;

function TTestRuntime.op_sum(var OP_Param: TOpParam): Variant;
var
  i: Integer;
  S: Double;
begin
  S := 0;
  for i := 0 to Length(OP_Param) - 1 do
    S := S + Double(OP_Param[i]);
  Result := S;
end;

procedure TTestSequenceRuntime.Say(const S: string);
begin
  GLog.Add(S);
end;

function TTestSequenceRuntime.op_Stage(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
begin
  Say('STAGE ' + VarToStr(OP_Param[0]));
  Result := True;
end;

function TTestSequenceRuntime.op_Delay(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
var
  D: Double;
begin
  D := Double(OP_Param[0]);
  Say(Format('WAIT %.2f', [D]));
  Do_Begin;
  Result := True;
  Owner.Post_Progress.PostExecuteM_NP(D, Do_End);
end;

function TTestSequenceRuntime.op_Done(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
begin
  Say('DONE ' + VarToStr(OP_Param[0]));
  Result := True;
end;

procedure TTestSequenceRuntime.Reg_RunTime;
begin
  inherited Reg_RunTime;
  Reg_Code_OpM('Stage', op_Stage);
  Reg_Code_OpM('Delay', op_Delay);
  Reg_Code_OpM('Done', op_Done);
end;

procedure TTestSequenceHost.DoDone(Sender: TExpression_Sequence);
begin
  Finished := True;
end;

constructor TTestAsyncRuntime.Create(AScheduler: TTestAsyncScheduler);
begin
  inherited Create;
  Scheduler := AScheduler;
  Reg_Code_OpM('Yield', op_Yield);
end;

function TTestAsyncRuntime.op_Yield(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
var
  P: PTestWait;
  NL: TOpCode_NonLinear;
  D: Double;
begin
  NL := OP_Code.NonLinear;
  if NL = nil then
    Exit(Null);
  D := Double(OP_Param[0]);
  New(P);
  P^.NL := NL;
  P^.Ticks := Round(D * 100);
  if P^.Ticks < 1 then
    P^.Ticks := 1;
  if Length(OP_Param) > 1 then
    P^.RV := OP_Param[1]
  else
    P^.RV := 1;
  Scheduler.Items.Add(P);
  NL.Do_Begin;
  Result := Null;
end;

constructor TTestAsyncScheduler.Create;
begin
  inherited Create;
  Items := TList.Create;
  Completed := 0;
  Matches := 0;
end;

destructor TTestAsyncScheduler.Destroy;
var
  i: Integer;
begin
  for i := 0 to Items.Count - 1 do
    Dispose(PTestWait(Items[i]));
  Items.Free;
  inherited Destroy;
end;

procedure TTestAsyncScheduler.Tick;
var
  i: Integer;
  P: PTestWait;
  NL: TOpCode_NonLinear;
  RV: Variant;
begin
  i := 0;
  while i < Items.Count do
  begin
    P := PTestWait(Items[i]);
    Dec(P^.Ticks);
    if P^.Ticks <= 0 then
    begin
      NL := P^.NL;
      RV := P^.RV;
      Items.Delete(i);
      Dispose(P);
      NL.Do_End(RV);
    end
    else
      Inc(i);
  end;
end;

procedure TTestAsyncScheduler.OnJobDone(Sender: TOpCode_NonLinear);
begin
  Inc(Completed);
  if (not VarIsNull(Sender.Result_)) and (Abs(Double(Sender.Result_) - 10) < 0.0001) then
    Inc(Matches);
end;

var
  RT: TTestRuntime;
  V: Variant;
  I: Integer;
  Vec: TExpressionValueVector;
  Mat: TExpressionValueMatrix;
  Lines: TCore_Strings;
  Seq: TExpression_Sequence;
  SeqHost: TTestSequenceHost;
  Pool: TOpCode_NonLinear_Pool;
  Sched: TTestAsyncScheduler;
  AsyncRT: TTestAsyncRuntime;
  Loops: Integer;
begin
  Passed := 0;
  Failed := 0;
  GLog := TStringList.Create;

  // --- basic expression evaluation
  CheckNum('arith precedence', EvaluateExpressionValue(True, '1 + 2 * 3'), 7);
  CheckNum('parentheses', EvaluateExpressionValue(True, '(1 + 2) * 3'), 9);
  CheckNum('power', EvaluateExpressionValue(True, '2^10'), 1024);
  CheckNum('div', EvaluateExpressionValue(True, '17 div 5'), 3);
  CheckNum('mod', EvaluateExpressionValue(True, '17 mod 5'), 2);
  CheckNum('sin pi', EvaluateExpressionValue(True, 'Sin(PI / 2)'), 1);
  CheckNum('sqrt sqr', EvaluateExpressionValue(True, 'Sqrt(144) + Sqr(3)'), 21);
  CheckNum('power function', EvaluateExpressionValue(True, 'Power(2, 8)'), 256);
  CheckNum('clamp', EvaluateExpressionValue(True, 'Clamp(120, 0, 100)'), 100);
  CheckNum('if then numeric', EvaluateExpressionValue(True, 'IfThen(3 < 5, 10, 20)'), 10);
  CheckStr('if then string', VarToStr(EvaluateExpressionValue(True, 'IfThen(3 < 5, ''pass'', ''fail'')')), 'pass');
  CheckStr('string concat', VarToStr(EvaluateExpressionValue(True, '''zExpr'' + ''ession''')), 'zExpression');
  CheckNum('tsC style', EvaluateExpressionValue(tsC, '1 + 2 * 3'), 7);
  CheckNum('cached eval repeat', EvaluateExpressionValue(True, '1 + 2 * 3'), 7);

  // --- custom runtime
  RT := TTestRuntime.Create;
  try
    CheckNum('custom var', EvaluateExpressionValue(True, 'x * 2 + y', RT), 30);
    CheckNum('custom method', EvaluateExpressionValue(True, 'double(x) + sum(1, 2, 3, 4)', RT), 30);
    RT.X := 50;
    RT.Y := 25;
    CheckNum('custom var cached hosts updated', EvaluateExpressionValue(True, 'x * 2 + y', RT), 125);
  finally
    RT.Free;
  end;

  // --- vector and matrix
  Vec := EvaluateExpressionVector('2 + 2; 3 * 3; Power(2, 5)');
  Check('vector count', Length(Vec) = 3);
  if Length(Vec) = 3 then
  begin
    CheckNum('vector 0', Vec[0], 4);
    CheckNum('vector 1', Vec[1], 9);
    CheckNum('vector 2', Vec[2], 32);
  end;
  Mat := EvaluateExpressionMatrix(2, 2, '1; 2; 3; 4');
  Check('matrix rows', Length(Mat) = 2);
  Check('matrix cols', (Length(Mat) = 2) and (Length(Mat[0]) = 2));
  if (Length(Mat) = 2) and (Length(Mat[0]) = 2) then
  begin
    CheckNum('matrix 0,0', Mat[0][0], 1);
    CheckNum('matrix 0,1', Mat[0][1], 2);
    CheckNum('matrix 1,0', Mat[1][0], 3);
    CheckNum('matrix 1,1', Mat[1][1], 4);
  end;

  // --- sequence automation
  GLog.Clear;
  SeqHost := TTestSequenceHost.Create;
  SeqHost.Finished := False;
  Lines := TCore_StringList.Create;
  Seq := TExpression_Sequence.Create;
  try
    Lines.Add('Stage(''one'')');
    Lines.Add('Delay(0.02)');
    Lines.Add('Stage(''two'')');
    Lines.Add('Done(''ok'')');
    Seq.Sequence_Class := TTestSequenceRuntime;
    Seq.On_Expression_Sequence_Done := SeqHost.DoDone;
    Check('sequence extract', Seq.Extract_Code(tsPascal, Lines));
    Check('sequence syntax', Seq.Check_Syntax);
    Seq.Run;
    I := 0;
    while (not SeqHost.Finished) and (I < 800) do
    begin
      Seq.Progress;
      Sleep(5);
      Inc(I);
    end;
    Check('sequence finished', SeqHost.Finished);
    Check('sequence no error', not Seq.Is_Error);
    Check('sequence events', GLog.Count = 4);
    if GLog.Count = 4 then
    begin
      CheckStr('seq event 0', GLog[0], 'STAGE one');
      CheckStr('seq event 1', GLog[1], 'WAIT 0.02');
      CheckStr('seq event 2', GLog[2], 'STAGE two');
      CheckStr('seq event 3', GLog[3], 'DONE ok');
    end;
  finally
    Seq.Free;
    Lines.Free;
    SeqHost.Free;
  end;

  // --- non-linear callback pool
  Sched := TTestAsyncScheduler.Create;
  Pool := TOpCode_NonLinear_Pool.Create;
  AsyncRT := TTestAsyncRuntime.Create(Sched);
  try
    Pool.Post_Execute_M(tsPascal, 'Yield(0.02, 7) + 3', AsyncRT, Sched.OnJobDone);
    Loops := 0;
    while ((Pool.Num > 0) or (Pool.Post___.Num > 0) or (Sched.Items.Count > 0)) and (Loops < 500) do
    begin
      Pool.Process;
      Sched.Tick;
      Sleep(10);
      Inc(Loops);
    end;
    Pool.Process;
    Sched.Tick;
    Pool.Process;
    Check('async pool completed', Sched.Completed = 1);
    Check('async pool result', Sched.Matches = 1);
    Check('async pool drained', (Sched.Items.Count = 0) and (Pool.Num = 0));
  finally
    AsyncRT.Free;
    Pool.Free;
    Sched.Free;
  end;

  GLog.Free;
  WriteLn(Format('zExpression self-test: passed=%d failed=%d', [Passed, Failed]));
  if Failed > 0 then
    Halt(1);
end.