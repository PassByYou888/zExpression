program _05_SequenceAutomation;
{$mode delphi}
{$H+}

uses
  SysUtils, Variants, Classes,
  Z.Core, Z.Notify, Z.Status, Z.Parsing, Z.OpCode, Z.Expression,
  Z.Expression.Sequence, ExpressionDemo.Kit;

type
  TConsoleSequenceRuntime = class(TExpression_Sequence_RunTime)
  public
    Log: TStrings;
    procedure Say(const S: string);
    function op_Stage(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    function op_Delay(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    function op_Done(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    procedure Reg_RunTime; override;
  end;

  TConsoleSequenceHost = class
  public
    Log: TStrings;
    Finished: Boolean;
    procedure DoCreateRunTime(Sender: TExpression_Sequence;
      NewRunTime: TExpression_Sequence_RunTime);
    procedure DoStep(Sender: TExpression_Sequence;
      Current_Step: TExpression_Sequence_RunTime);
    procedure DoDone(Sender: TExpression_Sequence);
  end;

procedure TConsoleSequenceRuntime.Say(const S: string);
begin
  if Log <> nil then
    Log.Add(S);
  WriteLn('  ', S);
end;

function TConsoleSequenceRuntime.op_Stage(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
begin
  if Length(OP_Param) > 0 then
    Say('STAGE  ' + VarToStr(OP_Param[0]))
  else
    Say('STAGE  <unnamed>');
  Result := True;
end;

function TConsoleSequenceRuntime.op_Delay(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
var
  D: Double;
begin
  D := 0.05;
  if Length(OP_Param) > 0 then
    D := Double(OP_Param[0]);
  Say(Format('WAIT   %.2f s (Do_Begin, resume via main-loop Post_Progress)', [D]));
  Do_Begin;
  Result := True;
  Owner.Post_Progress.PostExecuteM_NP(D, Do_End);
end;

function TConsoleSequenceRuntime.op_Done(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
begin
  if Length(OP_Param) > 0 then
    Say('DONE   ' + VarToStr(OP_Param[0]))
  else
    Say('DONE');
  Result := True;
end;

procedure TConsoleSequenceRuntime.Reg_RunTime;
begin
  inherited Reg_RunTime;
  Reg_Code_OpM('Stage', op_Stage);
  Reg_Code_OpM('Delay', op_Delay);
  Reg_Code_OpM('Done', op_Done);
end;

procedure TConsoleSequenceHost.DoCreateRunTime(Sender: TExpression_Sequence;
  NewRunTime: TExpression_Sequence_RunTime);
begin
  if NewRunTime is TConsoleSequenceRuntime then
    TConsoleSequenceRuntime(NewRunTime).Log := Log;
end;

procedure TConsoleSequenceHost.DoStep(Sender: TExpression_Sequence;
  Current_Step: TExpression_Sequence_RunTime);
begin
  WriteLn(Format('  STEP   line %d: %s', [Current_Step.Line, Current_Step.Code_.Text]));
end;

procedure TConsoleSequenceHost.DoDone(Sender: TExpression_Sequence);
begin
  Finished := True;
  WriteLn('  SEQUENCE COMPLETE');
end;

var
  Host: TConsoleSequenceHost;
  Seq: TExpression_Sequence;
  Lines: TCore_StringList;
  i: Integer;
  SyntaxOK, ExtractOK, OK: Boolean;
  ResultText: string;
begin
  Banner('zExpression Demo 05 - Sequence Automation',
    'TExpression_Sequence: multi-line script, Do_Begin/Do_End, main-loop Progress');

  Host := TConsoleSequenceHost.Create;
  Host.Log := TStringList.Create;
  Host.Finished := False;
  Lines := TCore_StringList.Create;
  Seq := TExpression_Sequence.Create;
  try
    Lines.Add('Stage(''Load package manifest'')');
    Lines.Add('Delay(0.12)');
    Lines.Add('Stage(''Verify package signature'')');
    Lines.Add('Delay(0.08)');
    Lines.Add('Stage(''Extract payload'')');
    Lines.Add('Delay(0.10)');
    Lines.Add('Stage(''Register application'')');
    Lines.Add('Delay(0.06)');
    Lines.Add('Stage(''Notify shell'')');
    Lines.Add('Done(''workflow-ready'')');

    Seq.Sequence_Class := TConsoleSequenceRuntime;
    Seq.On_Expression_Sequence_Create_RunTime := Host.DoCreateRunTime;
    Seq.On_Expression_Sequence_Step := Host.DoStep;
    Seq.On_Expression_Sequence_Done := Host.DoDone;
    Seq.DebugMode := False;

    ExtractOK := Seq.Extract_Code(tsPascal, Lines);
    SyntaxOK := ExtractOK and Seq.Check_Syntax;
    WriteLn('Extract_Code = ', ExtractOK, ', Check_Syntax = ', SyntaxOK);
    if not SyntaxOK then
    begin
      WriteLn('SYNTAX CHECK FAILED');
      Halt(1);
    end;

    WriteLn('Script lines: ', Lines.Count);
    WriteLn('Running...');
    Seq.Run;
    i := 0;
    while (not Host.Finished) and (i < 1200) do
    begin
      Seq.Progress;
      Sleep(5);
      Inc(i);
    end;

    OK := Host.Finished and (not Seq.Is_Error);
    WriteLn;
    PrintKV('events logged', IntToStr(Host.Log.Count));
    PrintKV('sequence runs', IntToStr(Seq.Run_Done_Num));
    PrintKV('is error', BoolToStr(Seq.Is_Error, True));
    if OK then
      ResultText := 'OK'
    else
      ResultText := 'FAILED';
    PrintKV('result', ResultText);
    if not OK then
      Halt(1);
  finally
    Seq.Free;
    Lines.Free;
    Host.Log.Free;
    Host.Free;
  end;
end.