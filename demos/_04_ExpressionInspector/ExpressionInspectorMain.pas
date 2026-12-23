unit ExpressionInspectorMain;
{$mode delphi}
{$H+}

interface

uses
  SysUtils, Classes, Variants, Types, Graphics, Controls, Forms, StdCtrls,
  ExtCtrls, ComCtrls, LCLType, Dialogs,
  Z.Core, Z.Parsing, Z.Expression, ExpressionDemo.Kit;

type
  TExpressionInspectorForm = class(TForm)
  private
    PanelHeader: TPanel;
    LblTitle: TLabel;
    LblSubtitle: TLabel;
    PanelBody: TPanel;
    PanelLeft: TPanel;
    LblSamples: TLabel;
    ListSamples: TListBox;
    PanelRight: TPanel;
    LblExpr: TLabel;
    MemoExpr: TMemo;
    PanelActions: TPanel;
    BtnEvaluate: TButton;
    BtnClear: TButton;
    LblHint: TLabel;
    LblResult: TLabel;
    MemoResult: TMemo;
    LblFunctions: TLabel;
    MemoFunctions: TMemo;
    StatusBar: TStatusBar;
    TimerSmoke: TTimer;
    procedure BuildUI;
    procedure FillCatalog;
    procedure DoEvaluate(Sender: TObject);
    procedure DoClear(Sender: TObject);
    procedure DoSampleClick(Sender: TObject);
    procedure DoSmokeTimer(Sender: TObject);
    procedure DoPanelResize(Sender: TObject);
    procedure LayoutRightPanel;
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  ExpressionInspectorForm: TExpressionInspectorForm;

implementation

constructor TExpressionInspectorForm.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Caption := 'zExpression Inspector';
  Width := 1120;
  Height := 760;
  Position := poScreenCenter;
  Color := RGBToColor(243, 245, 249);
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  BuildUI;
  FillCatalog;
  if ParamStr(1) = '--ui-smoke' then
    TimerSmoke.Enabled := True;
end;

procedure TExpressionInspectorForm.BuildUI;
begin
  PanelHeader := TPanel.Create(Self);
  PanelHeader.Parent := Self;
  PanelHeader.Align := alTop;
  PanelHeader.Height := 82;
  PanelHeader.BevelOuter := bvNone;
  PanelHeader.Color := RGBToColor(25, 39, 66);
  PanelHeader.ParentBackground := False;

  LblTitle := TLabel.Create(Self);
  LblTitle.Parent := PanelHeader;
  LblTitle.Left := 24;
  LblTitle.Top := 14;
  LblTitle.Caption := 'zExpression Inspector';
  LblTitle.Font.Name := 'Segoe UI';
  LblTitle.Font.Size := 20;
  LblTitle.Font.Style := [fsBold];
  LblTitle.Font.Color := clWhite;

  LblSubtitle := TLabel.Create(Self);
  LblSubtitle.Parent := PanelHeader;
  LblSubtitle.Left := 26;
  LblSubtitle.Top := 50;
  LblSubtitle.Caption := 'Dynamic expression parser - OpCode evaluator - built-in and custom functions';
  LblSubtitle.Font.Color := RGBToColor(178, 198, 228);

  PanelBody := TPanel.Create(Self);
  PanelBody.Parent := Self;
  PanelBody.Align := alClient;
  PanelBody.BevelOuter := bvNone;
  PanelBody.Color := RGBToColor(243, 245, 249);
  PanelBody.ParentBackground := False;

  PanelLeft := TPanel.Create(Self);
  PanelLeft.Parent := PanelBody;
  PanelLeft.Align := alLeft;
  PanelLeft.Width := 260;
  PanelLeft.BevelOuter := bvNone;
  PanelLeft.Color := RGBToColor(243, 245, 249);
  PanelLeft.ParentBackground := False;
  PanelLeft.BorderSpacing.Around := 14;

  LblSamples := TLabel.Create(Self);
  LblSamples.Parent := PanelLeft;
  LblSamples.Align := alTop;
  LblSamples.Height := 26;
  LblSamples.Caption := 'SAMPLE EXPRESSIONS';
  LblSamples.Font.Style := [fsBold];
  LblSamples.Font.Color := RGBToColor(52, 73, 107);

  ListSamples := TListBox.Create(Self);
  ListSamples.Parent := PanelLeft;
  ListSamples.Align := alClient;
  ListSamples.Font.Name := 'Consolas';
  ListSamples.Font.Size := 10;
  ListSamples.Items.Add('1 + 2 * 3');
  ListSamples.Items.Add('(1 + 2) * 3');
  ListSamples.Items.Add('2^10');
  ListSamples.Items.Add('Sin(PI / 2) * 10 + Sqrt(144)');
  ListSamples.Items.Add('Max(3, 9, 4) + Min(3, 9, 4)');
  ListSamples.Items.Add('Clamp(120, 0, 100)');
  ListSamples.Items.Add('IfThen(3 < 5, ''pass'', ''fail'')');
  ListSamples.Items.Add('''zExpr'' + ''ession''');
  ListSamples.Items.Add('Power(2, 8)');
  ListSamples.Items.Add('Round(3.14159 * 100)');
  ListSamples.OnClick := DoSampleClick;

  PanelRight := TPanel.Create(Self);
  PanelRight.Parent := PanelBody;
  PanelRight.Align := alClient;
  PanelRight.BevelOuter := bvNone;
  PanelRight.Color := RGBToColor(243, 245, 249);
  PanelRight.ParentBackground := False;
  PanelRight.BorderSpacing.Around := 14;

  LblExpr := TLabel.Create(Self);
  LblExpr.Parent := PanelRight;
  LblExpr.Align := alNone;
  LblExpr.Height := 24;
  LblExpr.Caption := 'EXPRESSION';
  LblExpr.Font.Style := [fsBold];
  LblExpr.Font.Color := RGBToColor(52, 73, 107);

  MemoExpr := TMemo.Create(Self);
  MemoExpr.Parent := PanelRight;
  MemoExpr.Align := alNone;
  MemoExpr.Height := 78;
  MemoExpr.Font.Name := 'Consolas';
  MemoExpr.Font.Size := 12;
  MemoExpr.ScrollBars := ssBoth;
  MemoExpr.Lines.Text := 'Sin(PI / 2) * 10 + Sqrt(144) + Max(3, 9, 4)';

  PanelActions := TPanel.Create(Self);
  PanelActions.Parent := PanelRight;
  PanelActions.Align := alNone;
  PanelActions.Height := 52;
  PanelActions.BevelOuter := bvNone;
  PanelActions.Color := RGBToColor(243, 245, 249);
  PanelActions.ParentBackground := False;

  BtnEvaluate := TButton.Create(Self);
  BtnEvaluate.Parent := PanelActions;
  BtnEvaluate.Left := 0;
  BtnEvaluate.Top := 10;
  BtnEvaluate.Width := 130;
  BtnEvaluate.Height := 34;
  BtnEvaluate.Caption := 'Evaluate';
  BtnEvaluate.Font.Style := [fsBold];
  BtnEvaluate.Default := True;
  BtnEvaluate.OnClick := DoEvaluate;

  BtnClear := TButton.Create(Self);
  BtnClear.Parent := PanelActions;
  BtnClear.Left := 142;
  BtnClear.Top := 10;
  BtnClear.Width := 100;
  BtnClear.Height := 34;
  BtnClear.Caption := 'Clear';
  BtnClear.OnClick := DoClear;

  LblHint := TLabel.Create(Self);
  LblHint.Parent := PanelActions;
  LblHint.Left := 262;
  LblHint.Top := 19;
  LblHint.Caption := 'Edit the formula and press Enter / Evaluate';
  LblHint.Font.Color := RGBToColor(104, 119, 143);

  LblResult := TLabel.Create(Self);
  LblResult.Parent := PanelRight;
  LblResult.Align := alNone;
  LblResult.Height := 26;
  LblResult.Caption := 'EVALUATION RESULT';
  LblResult.Font.Style := [fsBold];
  LblResult.Font.Color := RGBToColor(52, 73, 107);

  MemoResult := TMemo.Create(Self);
  MemoResult.Parent := PanelRight;
  MemoResult.Align := alNone;
  MemoResult.Height := 176;
  MemoResult.Font.Name := 'Consolas';
  MemoResult.Font.Size := 11;
  MemoResult.ScrollBars := ssBoth;
  MemoResult.ReadOnly := True;
  MemoResult.Color := RGBToColor(252, 253, 255);

  LblFunctions := TLabel.Create(Self);
  LblFunctions.Parent := PanelRight;
  LblFunctions.Align := alNone;
  LblFunctions.Height := 26;
  LblFunctions.Caption := 'BUILT-IN FUNCTION CATALOG (sample)';
  LblFunctions.Font.Style := [fsBold];
  LblFunctions.Font.Color := RGBToColor(52, 73, 107);

  MemoFunctions := TMemo.Create(Self);
  MemoFunctions.Parent := PanelRight;
  MemoFunctions.Align := alNone;
  MemoFunctions.Font.Name := 'Consolas';
  MemoFunctions.Font.Size := 10;
  MemoFunctions.ScrollBars := ssBoth;
  MemoFunctions.ReadOnly := True;
  MemoFunctions.Color := RGBToColor(252, 253, 255);

  StatusBar := TStatusBar.Create(Self);
  StatusBar.Parent := Self;
  StatusBar.SimplePanel := True;
  StatusBar.SimpleText := 'Ready';

  TimerSmoke := TTimer.Create(Self);
  TimerSmoke.Interval := 1200;
  TimerSmoke.Enabled := False;
  TimerSmoke.OnTimer := DoSmokeTimer;

  PanelRight.OnResize := DoPanelResize;
  OnShow := DoPanelResize;
  LayoutRightPanel;

  DoEvaluate(nil);
end;

procedure TExpressionInspectorForm.DoPanelResize(Sender: TObject);
begin
  LayoutRightPanel;
end;

procedure TExpressionInspectorForm.LayoutRightPanel;
var
  W, H: Integer;
begin
  W := PanelRight.ClientWidth;
  H := PanelRight.ClientHeight;
  if (W < 100) or (H < 300) then
    Exit;
  LblExpr.SetBounds(0, 0, W, 24);
  MemoExpr.SetBounds(0, 26, W, 78);
  PanelActions.SetBounds(0, 108, W, 52);
  LblResult.SetBounds(0, 164, W, 26);
  MemoResult.SetBounds(0, 194, W, 176);
  LblFunctions.SetBounds(0, 374, W, 26);
  MemoFunctions.SetBounds(0, 404, W, H - 404);
end;

procedure TExpressionInspectorForm.FillCatalog;
begin
  MemoFunctions.Lines.Text :=
    'Base Math' + LineEnding +
    '  Sin(x), Cos(x), Tan(x), ArcTan(x), Sqrt(x), Sqr(x), Exp(x), Ln(x)' + LineEnding +
    '  Power(a,b) / Pow(a,b), Round(x), Trunc(x), Int(x), Frac(x)' + LineEnding +
    '  Max(a,b,...), Min(a,b,...), Clamp(v,lo,hi), IfThen(cond,a,b)' + LineEnding +
    '  PI(), Random(), RandomFloat(), Bool(x), True(), False()' + LineEnding +
    '  Bit operations: ROL8/16/32/64, ROR8/16/32/64, Endian16/32/64, Not(x)' + LineEnding +
    LineEnding +
    'Base String' + LineEnding +
    '  Str(x), String(x), Text(x), SearchStr(pattern,text)' + LineEnding +
    '  ReplaceStr(source,old,new,OnlyWord,IgnoreCase)' + LineEnding +
    LineEnding +
    'Hex / Binary' + LineEnding +
    '  ToHex(x), Hex8/16/32/64, ToBin(x), Bin8/16/32/64' + LineEnding +
    LineEnding +
    'Vector & Matrix Helpers (host API)' + LineEnding +
    '  EvaluateExpressionVector("expr1; expr2; ...")' + LineEnding +
    '  EvaluateExpressionMatrix(W, H, "expr1; expr2; ...")' + LineEnding +
    LineEnding +
    'Custom Runtime' + LineEnding +
    '  Derive from TOpCustomRunTime and register callbacks with RegOpM().' + LineEnding +
    '  Each instance can bind host variables, state and domain-specific functions.' + LineEnding +
    LineEnding +
    'Non-Linear Flow' + LineEnding +
    '  TExpression_Sequence drives multi-line scripts; a callback may call Do_Begin()' + LineEnding +
    '  and later Do_End() from a scheduled main-loop progress event.';
end;

procedure TExpressionInspectorForm.DoEvaluate(Sender: TObject);
var
  Expr: string;
  V: Variant;
begin
  Expr := Trim(MemoExpr.Text);
  if Expr = '' then
  begin
    MemoResult.Lines.Text := 'Enter an expression first.';
    StatusBar.SimpleText := 'Nothing to evaluate';
    Exit;
  end;
  try
    V := EvaluateExpressionValue(True, Expr);
    MemoResult.Lines.Clear;
    MemoResult.Lines.Add('Value : ' + VText(V));
    MemoResult.Lines.Add('Type  : Variant type code ' + IntToStr(VarType(V)));
    MemoResult.Lines.Add('Expr  : ' + Expr);
    MemoResult.Lines.Add('');
    MemoResult.Lines.Add('Evaluation completed by Z.Expression + Z.OpCode runtime.');
    StatusBar.SimpleText := 'Evaluated successfully';
  except
    on E: Exception do
    begin
      MemoResult.Lines.Clear;
      MemoResult.Lines.Add('ERROR: ' + E.Message);
      StatusBar.SimpleText := 'Evaluation failed';
    end;
  end;
end;

procedure TExpressionInspectorForm.DoClear(Sender: TObject);
begin
  MemoExpr.Text := '';
  MemoResult.Clear;
  StatusBar.SimpleText := 'Cleared';
  MemoExpr.SetFocus;
end;

procedure TExpressionInspectorForm.DoSampleClick(Sender: TObject);
begin
  if ListSamples.ItemIndex >= 0 then
  begin
    MemoExpr.Text := ListSamples.Items[ListSamples.ItemIndex];
    DoEvaluate(nil);
  end;
end;

procedure TExpressionInspectorForm.DoSmokeTimer(Sender: TObject);
begin
  TimerSmoke.Enabled := False;
  Close;
end;

end.