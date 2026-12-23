program _07_AsyncCallbackPool;
{$mode delphi}
{$H+}

uses
  SysUtils, Variants, Classes,
  Z.Core, Z.Status, Z.Parsing, Z.OpCode, Z.Expression, ExpressionDemo.Kit;

type
  TAsyncScheduler = class;

  TWaitItem = record
    NonLinear: TOpCode_NonLinear;
    Ticks: Integer;
    ResumeValue: Variant;
  end;
  PWaitItem = ^TWaitItem;

  TAsyncRuntime = class(TOpCustomRunTime)
  public
    Scheduler: TAsyncScheduler;
    JobName: string;
    Expected: Double;
    FinalResult: Double;
    constructor Create(Sched: TAsyncScheduler; const AName: string; AExpected: Double);
    function op_Yield(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
  end;

  TAsyncScheduler = class
  public
    Items: TList;
    Completed: Integer;
    Matches: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Tick;
    procedure OnJobDone(Sender: TOpCode_NonLinear);
  end;

constructor TAsyncRuntime.Create(Sched: TAsyncScheduler; const AName: string;
  AExpected: Double);
begin
  inherited Create;
  Scheduler := Sched;
  JobName := AName;
  Expected := AExpected;
  FinalResult := 0;
  Reg_Code_OpM('Yield', op_Yield);
end;

function TAsyncRuntime.op_Yield(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
  OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
var
  P: PWaitItem;
  NL: TOpCode_NonLinear;
  D: Double;
begin
  NL := OP_Code.NonLinear;
  if NL = nil then
    Exit(Null);
  D := 0.05;
  if Length(OP_Param) > 0 then
    D := Double(OP_Param[0]);
  New(P);
  P^.NonLinear := NL;
  P^.Ticks := Round(D * 100);
  if P^.Ticks < 1 then
    P^.Ticks := 1;
  if Length(OP_Param) > 1 then
    P^.ResumeValue := OP_Param[1]
  else
    P^.ResumeValue := 1;
  Scheduler.Items.Add(P);
  NL.Do_Begin;
  Result := Null;
  WriteLn(Format('  POST   %-12s pauses at Yield(%.2f, %s) - main loop will resume it',
    [TAsyncRuntime(NL.OpRunTime).JobName, D, VText(P^.ResumeValue)]));
end;

constructor TAsyncScheduler.Create;
begin
  inherited Create;
  Items := TList.Create;
  Completed := 0;
  Matches := 0;
end;

destructor TAsyncScheduler.Destroy;
var
  i: Integer;
begin
  for i := 0 to Items.Count - 1 do
    Dispose(PWaitItem(Items[i]));
  Items.Free;
  inherited Destroy;
end;

procedure TAsyncScheduler.Tick;
var
  i: Integer;
  P: PWaitItem;
  NL: TOpCode_NonLinear;
  RV: Variant;
begin
  i := 0;
  while i < Items.Count do
  begin
    P := PWaitItem(Items[i]);
    Dec(P^.Ticks);
    if P^.Ticks <= 0 then
    begin
      NL := P^.NonLinear;
      RV := P^.ResumeValue;
      Items.Delete(i);
      Dispose(P);
      NL.Do_End(RV);
    end
    else
      Inc(i);
  end;
end;

procedure TAsyncScheduler.OnJobDone(Sender: TOpCode_NonLinear);
var
  RT: TAsyncRuntime;
  V: Double;
begin
  RT := TAsyncRuntime(Sender.OpRunTime);
  Inc(Completed);
  V := Double(Sender.Result_);
  RT.FinalResult := V;
  if Abs(V - RT.Expected) < 0.0001 then
    Inc(Matches);
  WriteLn(Format('  DONE   %-12s result = %s (expected %s)',
    [RT.JobName, VText(Sender.Result_), FormatFloat('0.##', RT.Expected)]));
end;

var
  Pool: TOpCode_NonLinear_Pool;
  Sched: TAsyncScheduler;
  Rts: array[0..3] of TAsyncRuntime;
  i, Loops: Integer;
  AllOK: Boolean;
  ResultText: string;
begin
  Banner('zExpression Demo 07 - Async Callback Pool',
    'TOpCode_NonLinear_Pool: post expressions, pause inside Yield, resume from main-loop scheduler');

  Sched := TAsyncScheduler.Create;
  Pool := TOpCode_NonLinear_Pool.Create;
  try
    Rts[0] := TAsyncRuntime.Create(Sched, 'plain-sum', 101);
    Rts[1] := TAsyncRuntime.Create(Sched, 'max-then-wait', 10);
    Rts[2] := TAsyncRuntime.Create(Sched, 'two-yields', 52);
    Rts[3] := TAsyncRuntime.Create(Sched, 'product-wait', 101);

    WriteLn('Posting 4 non-linear expressions into the pool...');
    Pool.Post_Execute_M(tsPascal, 'Yield(0.05, 1) + 100', Rts[0], Sched.OnJobDone);
    Pool.Post_Execute_M(tsPascal, 'Max(5, 9) + Yield(0.10, 1)', Rts[1], Sched.OnJobDone);
    Pool.Post_Execute_M(tsPascal, 'Yield(0.02, 1) + Yield(0.04, 1) + 50', Rts[2], Sched.OnJobDone);
    Pool.Post_Execute_M(tsPascal, '10 * 10 + Yield(0.08, 1)', Rts[3], Sched.OnJobDone);

    WriteLn('Main loop: Pool.Process + Scheduler.Tick ...');
    Loops := 0;
    while ((Pool.Num > 0) or (Pool.Post___.Num > 0) or (Sched.Items.Count > 0)) and (Loops < 1000) do
    begin
      Pool.Process;
      Sched.Tick;
      Sleep(10);
      Inc(Loops);
    end;
    Pool.Process;
    Sched.Tick;
    Pool.Process;

    AllOK := (Sched.Completed = 4) and (Sched.Matches = 4) and
      (Sched.Items.Count = 0) and (Pool.Num = 0) and (Pool.Post___.Num = 0);
    WriteLn;
    PrintKV('completed jobs', IntToStr(Sched.Completed));
    PrintKV('matched expectations', IntToStr(Sched.Matches));
    PrintKV('pending wait items', IntToStr(Sched.Items.Count));
    PrintKV('pending pool items', IntToStr(Pool.Num));
    PrintKV('main loop iterations', IntToStr(Loops));
    if AllOK then
      ResultText := 'OK'
    else
      ResultText := 'FAILED';
    PrintKV('result', ResultText);

    for i := 0 to 3 do
      Rts[i].Free;
    if not AllOK then
      Halt(1);
  finally
    Pool.Free;
    Sched.Free;
  end;
end.