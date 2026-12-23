unit NonLinearFlowStudioMain;
{$mode delphi}
{$H+}

interface

uses
  SysUtils, Classes, Variants, Types, Graphics, Controls, Forms, StdCtrls,
  ExtCtrls, ComCtrls, LCLType, Dialogs,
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
  private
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
    FSeq: TExpression_Sequence;
    FFinished: Boolean;
    procedure BuildUI;
    procedure SetSampleScript;
    procedure AppendLog(const S: string);
    procedure DoRun(Sender: TObject);
    procedure DoReset(Sender: TObject);
    procedure DoPulse(Sender: TObject);
    procedure DoStartTimer(Sender: TObject);
    procedure DoSmokeTimer(Sender: TObject);
    procedure DoCreateRunTime(Sender: TExpression_Sequence;
      NewRunTime: TExpression_Sequence_RunTime);
    procedure DoStep(Sender: TExpression_Sequence;
      Current_Step: TExpression_Sequence_RunTime);
    procedure DoDone(Sender: TExpression_Sequence);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  FlowStudioForm: TFlowStudioForm;

implementation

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

constructor TFlowStudioForm.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Caption := 'zExpression Non-Linear Flow Studio';
  Width := 1160;
  Height := 740;
  Position := poScreenCenter;
  Color := RGBToColor(243, 245, 249);
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  FSeq := nil;
  FFinished := True;
  BuildUI;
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

procedure TFlowStudioForm.BuildUI;
begin
  PanelHeader := TPanel.Create(Self);
  PanelHeader.Parent := Self;
  PanelHeader.Align := alTop;
  PanelHeader.Height := 82;
  PanelHeader.BevelOuter := bvNone;
  PanelHeader.Color := RGBToColor(20, 34, 58);
  PanelHeader.ParentBackground := False;

  LblTitle := TLabel.Create(Self);
  LblTitle.Parent := PanelHeader;
  LblTitle.Left := 24;
  LblTitle.Top := 14;
  LblTitle.Caption := 'zExpression Non-Linear Flow Studio';
  LblTitle.Font.Name := 'Segoe UI';
  LblTitle.Font.Size := 20;
  LblTitle.Font.Style := [fsBold];
  LblTitle.Font.Color := clWhite;

  LblSubtitle := TLabel.Create(Self);
  LblSubtitle.Parent := PanelHeader;
  LblSubtitle.Left := 26;
  LblSubtitle.Top := 50;
  LblSubtitle.Caption := 'TExpression_Sequence - pause with Do_Begin - resume from the main-loop Progress callback';
  LblSubtitle.Font.Color := RGBToColor(178, 198, 228);

  PanelMain := TPanel.Create(Self);
  PanelMain.Parent := Self;
  PanelMain.Align := alClient;
  PanelMain.BevelOuter := bvNone;
  PanelMain.Color := RGBToColor(243, 245, 249);
  PanelMain.ParentBackground := False;

  PanelLeft := TPanel.Create(Self);
  PanelLeft.Parent := PanelMain;
  PanelLeft.Align := alLeft;
  PanelLeft.Width := 470;
  PanelLeft.BevelOuter := bvNone;
  PanelLeft.Color := RGBToColor(243, 245, 249);
  PanelLeft.ParentBackground := False;
  PanelLeft.BorderSpacing.Around := 14;

  LblScript := TLabel.Create(Self);
  LblScript.Parent := PanelLeft;
  LblScript.Align := alTop;
  LblScript.Height := 26;
  LblScript.Caption := 'WORKFLOW SCRIPT (expression per line)';
  LblScript.Font.Style := [fsBold];
  LblScript.Font.Color := RGBToColor(52, 73, 107);

  PanelButtons := TPanel.Create(Self);
  PanelButtons.Parent := PanelLeft;
  PanelButtons.Align := alBottom;
  PanelButtons.Height := 50;
  PanelButtons.BevelOuter := bvNone;
  PanelButtons.Color := RGBToColor(243, 245, 249);
  PanelButtons.ParentBackground := False;

  BtnRun := TButton.Create(Self);
  BtnRun.Parent := PanelButtons;
  BtnRun.Left := 0;
  BtnRun.Top := 10;
  BtnRun.Width := 150;
  BtnRun.Height := 34;
  BtnRun.Caption := 'Run workflow';
  BtnRun.Font.Style := [fsBold];
  BtnRun.OnClick := DoRun;

  BtnReset := TButton.Create(Self);
  BtnReset.Parent := PanelButtons;
  BtnReset.Left := 162;
  BtnReset.Top := 10;
  BtnReset.Width := 140;
  BtnReset.Height := 34;
  BtnReset.Caption := 'Reset sample';
  BtnReset.OnClick := DoReset;

  MemoScript := TMemo.Create(Self);
  MemoScript.Parent := PanelLeft;
  MemoScript.Align := alClient;
  MemoScript.Font.Name := 'Consolas';
  MemoScript.Font.Size := 11;
  MemoScript.ScrollBars := ssBoth;
  MemoScript.Color := clWhite;

  PanelRight := TPanel.Create(Self);
  PanelRight.Parent := PanelMain;
  PanelRight.Align := alClient;
  PanelRight.BevelOuter := bvNone;
  PanelRight.Color := RGBToColor(243, 245, 249);
  PanelRight.ParentBackground := False;
  PanelRight.BorderSpacing.Around := 14;

  LblLog := TLabel.Create(Self);
  LblLog.Parent := PanelRight;
  LblLog.Align := alTop;
  LblLog.Height := 26;
  LblLog.Caption := 'MAIN-LOOP EXECUTION LOG';
  LblLog.Font.Style := [fsBold];
  LblLog.Font.Color := RGBToColor(52, 73, 107);

  ProgressBar := TProgressBar.Create(Self);
  ProgressBar.Parent := PanelRight;
  ProgressBar.Align := alBottom;
  ProgressBar.Height := 18;
  ProgressBar.Min := 0;
  ProgressBar.Max := 100;
  ProgressBar.Position := 0;

  MemoLog := TMemo.Create(Self);
  MemoLog.Parent := PanelRight;
  MemoLog.Align := alClient;
  MemoLog.Font.Name := 'Consolas';
  MemoLog.Font.Size := 11;
  MemoLog.ScrollBars := ssBoth;
  MemoLog.ReadOnly := True;
  MemoLog.Color := RGBToColor(252, 253, 255);

  StatusBar := TStatusBar.Create(Self);
  StatusBar.Parent := Self;
  StatusBar.SimplePanel := True;
  StatusBar.SimpleText := 'Idle - click Run workflow to start the non-linear sequence.';

  TimerPulse := TTimer.Create(Self);
  TimerPulse.Interval := 30;
  TimerPulse.Enabled := False;
  TimerPulse.OnTimer := DoPulse;

  TimerStart := TTimer.Create(Self);
  TimerStart.Interval := 350;
  TimerStart.Enabled := False;
  TimerStart.OnTimer := DoStartTimer;

  TimerSmoke := TTimer.Create(Self);
  TimerSmoke.Interval := 2400;
  TimerSmoke.Enabled := False;
  TimerSmoke.OnTimer := DoSmokeTimer;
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