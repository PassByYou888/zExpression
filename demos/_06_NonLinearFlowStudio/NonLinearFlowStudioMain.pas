unit NonLinearFlowStudioMain;
{
  zExpression Non-Linear Flow Studio - Lazarus/FPC LCL demo.

  Every control and every piece of layout lives in NonLinearFlowStudioMain.lfm
  so the form can be opened and edited in the Lazarus Form Designer.  This unit
  only wires behavior and data; it never creates controls or positions them in
  code.
}
{$mode delphi}
{$H+}

interface

uses
  SysUtils, Classes, Variants, Graphics, Controls, Forms, StdCtrls, ExtCtrls,
  ComCtrls,
  Z.Core, Z.Notify, Z.Status, Z.Parsing, Z.OpCode, Z.Expression,
  Z.Expression.Sequence;

type
  TFlowStudioForm = class;

  TFlowStudioRuntime = class(TExpression_Sequence_RunTime)
  public
    Host: TFlowStudioForm;
    function op_Stage(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    function op_Delay(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    function op_Done(Sender: TOpCustomRunTime; OP_RT_Data: POpRTData;
      OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
    procedure Reg_RunTime; override;
  end;

  TFlowStudioForm = class(TForm)
  published
    PanelHeader: TPanel;
    LblTitle: TLabel;
    LblSubtitle: TLabel;
    PanelMain: TPanel;
    PanelLeft: TPanel;
    LblScript: TLabel;
    MemoScript: TMemo;
    PanelButtons: TPanel;
    BtnRun: TButton;
    BtnReset: TButton;
    PanelRight: TPanel;
    LblLog: TLabel;
    MemoLog: TMemo;
    ProgressBar: TProgressBar;
    StatusBar: TStatusBar;
    TimerPulse: TTimer;
    TimerStart: TTimer;
    TimerSmoke: TTimer;

    procedure DoFormCreate(Sender: TObject);
    procedure DoRun(Sender: TObject);
    procedure DoReset(Sender: TObject);
    procedure DoPulse(Sender: TObject);
    procedure DoStartTimer(Sender: TObject);
    procedure DoSmokeTimer(Sender: TObject);
  private
    FSeq: TExpression_Sequence;
    FFinished: Boolean;
    procedure SetSampleScript;
    procedure AppendLog(const S: string);
    procedure DoCreateRunTime(Sender: TExpression_Sequence;
      NewRunTime: TExpression_Sequence_RunTime);
    procedure DoStep(Sender: TExpression_Sequence;
      Current_Step: TExpression_Sequence_RunTime);
    procedure DoDone(Sender: TExpression_Sequence);
  public
    destructor Destroy; override;
  end;

var
  FlowStudioForm: TFlowStudioForm;

implementation

{$R *.lfm}

function TFlowStudioRuntime.op_Stage(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
begin
  if Host <> nil then
    if Length(OP_Param) > 0 then
      Host.AppendLog('STAGE  ' + VarToStr(OP_Param[0]))
    else
      Host.AppendLog('STAGE  <unnamed>');
  Result := True;
end;

function TFlowStudioRuntime.op_Delay(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
var
  D: Double;
begin
  D := 0.05;
  if Length(OP_Param) > 0 then
    D := Double(OP_Param[0]);
  if Host <> nil then
    Host.AppendLog(Format('PAUSE  %.2f s -> Do_Begin(), resumed by Post_Progress callback', [D]));
  Do_Begin;
  Result := True;
  Owner.Post_Progress.PostExecuteM_NP(D, Do_End);
end;

function TFlowStudioRuntime.op_Done(Sender: TOpCustomRunTime;
  OP_RT_Data: POpRTData; OP_Code: TOpCode; var OP_Param: TOpParam): Variant;
begin
  if Host <> nil then
    if Length(OP_Param) > 0 then
      Host.AppendLog('DONE   ' + VarToStr(OP_Param[0]))
    else
      Host.AppendLog('DONE');
  Result := True;
end;

procedure TFlowStudioRuntime.Reg_RunTime;
begin
  inherited Reg_RunTime;
  Reg_Code_OpM('Stage', op_Stage);
  Reg_Code_OpM('Delay', op_Delay);
  Reg_Code_OpM('Done', op_Done);
end;

procedure TFlowStudioForm.DoFormCreate(Sender: TObject);
begin
  FSeq := nil;
  FFinished := True;
  SetSampleScript;
  if (ParamStr(1) = '--auto-run') or (ParamStr(1) = '--ui-smoke') then
    TimerStart.Enabled := True;
  if ParamStr(1) = '--ui-smoke' then
    TimerSmoke.Enabled := True;
end;

destructor TFlowStudioForm.Destroy;
begin
  FSeq.Free;
  inherited Destroy;
end;

procedure TFlowStudioForm.SetSampleScript;
begin
  MemoScript.Lines.Clear;
  MemoScript.Lines.Add('Stage(''Bootstrap expression runtime'')');
  MemoScript.Lines.Add('Delay(0.25)');
  MemoScript.Lines.Add('Stage(''Parse linear workflow'')');
  MemoScript.Lines.Add('Delay(0.25)');
  MemoScript.Lines.Add('Stage(''Pause at async boundary'')');
  MemoScript.Lines.Add('Delay(0.35)');
  MemoScript.Lines.Add('Stage(''Resume from main-loop callback'')');
  MemoScript.Lines.Add('Delay(0.20)');
  MemoScript.Lines.Add('Stage(''Commit workflow state'')');
  MemoScript.Lines.Add('Delay(0.15)');
  MemoScript.Lines.Add('Done(''workflow-ready'')');
end;

procedure TFlowStudioForm.AppendLog(const S: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss.zzz', Now) + '   ' + S);
  MemoLog.SelStart := Length(MemoLog.Text);
  MemoLog.SelLength := 0;
end;

procedure TFlowStudioForm.DoRun(Sender: TObject);
var
  Lines: TCore_StringList;
  i: Integer;
  ExtractOK, SyntaxOK: Boolean;
begin
  if (FSeq <> nil) and (not FFinished) then
    Exit;
  TimerPulse.Enabled := False;
  FSeq.Free;
  FSeq := nil;
  MemoLog.Clear;
  ProgressBar.Position := 0;
  BtnRun.Enabled := False;
  StatusBar.SimpleText := 'Preparing workflow...';

  FSeq := TExpression_Sequence.Create;
  FSeq.Sequence_Class := TFlowStudioRuntime;
  FSeq.On_Expression_Sequence_Create_RunTime := DoCreateRunTime;
  FSeq.On_Expression_Sequence_Step := DoStep;
  FSeq.On_Expression_Sequence_Done := DoDone;

  Lines := TCore_StringList.Create;
  try
    for i := 0 to MemoScript.Lines.Count - 1 do
      Lines.Add(MemoScript.Lines[i]);
    ExtractOK := FSeq.Extract_Code(tsPascal, Lines);
    SyntaxOK := ExtractOK and FSeq.Check_Syntax;
    ProgressBar.Max := Lines.Count + 1;
  finally
    Lines.Free;
  end;

  if not SyntaxOK then
  begin
    AppendLog('ERROR  syntax check failed; workflow not started.');
    StatusBar.SimpleText := 'Syntax error - fix the script and run again.';
    BtnRun.Enabled := True;
    Exit;
  end;

  FFinished := False;
  AppendLog('RUN    sequence started; main loop will drive Progress every 30 ms');
  FSeq.Run;
  TimerPulse.Enabled := True;
  StatusBar.SimpleText := 'Running - non-linear pauses are resumed by Post_Progress callbacks.';
end;

procedure TFlowStudioForm.DoReset(Sender: TObject);
begin
  if (FSeq <> nil) and (not FFinished) then
    Exit;
  SetSampleScript;
  MemoLog.Clear;
  ProgressBar.Position := 0;
  StatusBar.SimpleText := 'Sample script restored.';
end;

procedure TFlowStudioForm.DoPulse(Sender: TObject);
begin
  if FSeq = nil then
  begin
    TimerPulse.Enabled := False;
    Exit;
  end;
  FSeq.Progress;
  if FFinished then
  begin
    TimerPulse.Enabled := False;
    BtnRun.Enabled := True;
  end;
end;

procedure TFlowStudioForm.DoStartTimer(Sender: TObject);
begin
  TimerStart.Enabled := False;
  DoRun(nil);
end;

procedure TFlowStudioForm.DoSmokeTimer(Sender: TObject);
begin
  TimerSmoke.Enabled := False;
  Close;
end;

procedure TFlowStudioForm.DoCreateRunTime(Sender: TExpression_Sequence;
  NewRunTime: TExpression_Sequence_RunTime);
begin
  if NewRunTime is TFlowStudioRuntime then
    TFlowStudioRuntime(NewRunTime).Host := Self;
end;

procedure TFlowStudioForm.DoStep(Sender: TExpression_Sequence;
  Current_Step: TExpression_Sequence_RunTime);
begin
  if Current_Step.Line > 0 then
    ProgressBar.Position := Current_Step.Line
  else
    ProgressBar.Position := ProgressBar.Position + 1;
end;

procedure TFlowStudioForm.DoDone(Sender: TExpression_Sequence);
begin
  FFinished := True;
  if FSeq <> nil then
    if FSeq.Is_Error then
      StatusBar.SimpleText := 'Workflow finished with an error.'
    else
      StatusBar.SimpleText := 'Workflow complete - all paused callbacks resumed.';
  ProgressBar.Position := ProgressBar.Max;
  BtnRun.Enabled := True;
end;

end.