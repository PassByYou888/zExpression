program _90_DelphiCompatibility;
{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Variants, System.Classes,
  Z.Core, Z.Status, Z.Parsing, Z.OpCode, Z.Expression, Z.Expression.Sequence;

type
  TCompatRuntime = class(TOpCustomRunTime)
  private
    FX: Double;
  public
    constructor Create;
    function op_x(var OP_Param: TOpParam): Variant;
    function op_triple(var OP_Param: TOpParam): Variant;
    property X: Double read FX write FX;
  end;

  TCompatSequenceRuntime = class(TExpression_Sequence_RunTime)
  public
    function op_Stage(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    function op_Delay(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    procedure Reg_RunTime; override;
  end;

  TCompatSequenceHost = class
  public
    Finished: Boolean;
    procedure OnDone(Sender: TExpression_Sequence);
  end;

constructor TCompatRuntime.Create;
begin
  inherited Create;
  FX := 7;
  RegOpM('x', op_x);
  RegOpM('triple', op_triple);
end;

function TCompatRuntime.op_x(var OP_Param: TOpParam): Variant;
begin
  Result := FX;
end;

function TCompatRuntime.op_triple(var OP_Param: TOpParam): Variant;
begin
  Result := Double(OP_Param[0]) * 3;
end;

function TCompatSequenceRuntime.op_Stage(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
begin
  WriteLn('  STAGE ', VarToStr(OP_Param[0]));
  Result := True;
end;

function TCompatSequenceRuntime.op_Delay(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
var
  D: Double;
begin
  D := Double(OP_Param[0]);
  WriteLn(Format('  WAIT  %.2f s', [D]));
  Do_Begin;
  Result := True;
  Owner.Post_Progress.PostExecuteM_NP(D, Do_End);
end;

procedure TCompatSequenceRuntime.Reg_RunTime;
begin
  inherited Reg_RunTime;
  Reg_Code_OpM('Stage', op_Stage);
  Reg_Code_OpM('Delay', op_Delay);
end;

procedure TCompatSequenceHost.OnDone(Sender: TExpression_Sequence);
begin
  Finished := True;
end;

var
  RT: TCompatRuntime;
  Vec: TExpressionValueVector;
  Lines: TCore_Strings;
  Seq: TExpression_Sequence;
  Host: TCompatSequenceHost;
  I, Loops: Integer;
  ResultText: string;
  AllOK: Boolean;
begin
  AllOK := True;
  WriteLn('zExpression Delphi compatibility demo');
  WriteLn('1 + 2 * 3 = ', VarToStr(EvaluateExpressionValue('1 + 2 * 3')));
  if Abs(Double(EvaluateExpressionValue('1 + 2 * 3')) - 7) > 0.0001 then
    AllOK := False;

  RT := TCompatRuntime.Create;
  try
    WriteLn('custom live expression x * 2 + triple(4) = ',
      VarToStr(EvaluateExpressionValue('x * 2 + triple(4)', RT)));
    if Abs(Double(EvaluateExpressionValue('x * 2 + triple(4)', RT)) - 26) > 0.0001 then
      AllOK := False;
  finally
    RT.Free;
  end;

  Vec := EvaluateExpressionVector('2 + 2; 3 * 3; Power(2, 5)');
  WriteLn('vector count = ', Length(Vec));
  if (Length(Vec) <> 3) or (Abs(Double(Vec[1]) - 9) > 0.0001) then
    AllOK := False;

  WriteLn('running non-linear sequence in main loop...');
  Host := TCompatSequenceHost.Create;
  Host.Finished := False;
  Lines := TCore_StringList.Create;
  Seq := TExpression_Sequence.Create;
  try
    Lines.Add('Stage(''Delphi host'')');
    Lines.Add('Delay(0.05)');
    Lines.Add('Stage(''callback resumed'')');
    Seq.Sequence_Class := TCompatSequenceRuntime;
    Seq.On_Expression_Sequence_Done := Host.OnDone;
    if not Seq.Extract_Code(tsPascal, Lines) then
      AllOK := False;
    if not Seq.Check_Syntax then
      AllOK := False;
    Seq.Run;
    Loops := 0;
    while (not Host.Finished) and (Loops < 200) do
    begin
      Seq.Progress;
      Sleep(5);
      Inc(Loops);
    end;
    if not Host.Finished then
      AllOK := False;
    if Seq.Is_Error then
      AllOK := False;
  finally
    Seq.Free;
    Lines.Free;
    Host.Free;
  end;

  if AllOK then
    ResultText := 'OK'
  else
    ResultText := 'FAILED';
  WriteLn('Delphi compatibility result: ', ResultText);
  if not AllOK then
    Halt(1);
end.