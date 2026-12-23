unit ExpressionInspectorMain;
{
  zExpression Inspector - Lazarus/FPC LCL demo.

  Every control and every piece of layout lives in ExpressionInspectorMain.lfm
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
  Z.Core, Z.Parsing, Z.Expression, ExpressionDemo.Kit;

type
  TExpressionInspectorForm = class(TForm)
  published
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

    procedure DoFormCreate(Sender: TObject);
    procedure DoEvaluate(Sender: TObject);
    procedure DoClear(Sender: TObject);
    procedure DoSampleClick(Sender: TObject);
    procedure DoSmokeTimer(Sender: TObject);
  private
    procedure FillCatalog;
  public
  end;

var
  ExpressionInspectorForm: TExpressionInspectorForm;

implementation

{$R *.lfm}

procedure TExpressionInspectorForm.DoFormCreate(Sender: TObject);
begin
  FillCatalog;
  DoEvaluate(nil);
  if ParamStr(1) = '--ui-smoke' then
    TimerSmoke.Enabled := True;
end;

procedure TExpressionInspectorForm.FillCatalog;
begin
  ListSamples.Items.Clear;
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