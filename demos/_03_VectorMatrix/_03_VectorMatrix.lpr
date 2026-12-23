program _03_VectorMatrix;
{$mode delphi}
{$H+}

uses
  SysUtils, Variants, Z.Core, Z.Expression, ExpressionDemo.Kit;

var
  Expr: string;
  Vec: TExpressionValueVector;
  Mat: TExpressionValueMatrix;
  x, y: Integer;
begin
  Banner('zExpression Demo 03 - Vector and Matrix Batch Evaluation',
    'EvaluateExpressionVector / EvaluateExpressionMatrix for batch formulas');

  Expr := '';
  for x := 1 to 8 do
  begin
    if Expr <> '' then
      Expr := Expr + '; ';
    Expr := Expr + Format('(%d * %d) + Sqrt(%d)', [x, x + 1, x * 4]);
  end;

  Vec := EvaluateExpressionVector(Expr);
  WriteLn('Vector expression: ', Expr);
  WriteLn('Vector result count: ', Length(Vec));
  for x := 0 to High(Vec) do
    WriteLn(Format('  [%d] = %s', [x, VText(Vec[x])]));

  WriteLn;
  Expr := '';
  for y := 0 to 3 do
    for x := 0 to 3 do
    begin
      if Expr <> '' then
        Expr := Expr + '; ';
      Expr := Expr + Format('Round(Sin(%d * 0.5) * Cos(%d * 0.25) * 100)', [x + 1, y + 1]);
    end;

  Mat := EvaluateExpressionMatrix(4, 4, Expr);
  WriteLn('4 x 4 matrix: Round(Sin((x+1)*0.5) * Cos((y+1)*0.25) * 100)');
  for y := 0 to High(Mat) do
  begin
    for x := 0 to High(Mat[y]) do
      Write(Format('%10s', [VText(Mat[y][x])]));
    WriteLn;
  end;

  WriteLn;
  PrintKV('vector values', IntToStr(Length(Vec)));
  PrintKV('matrix size', Format('%d x %d', [Length(Mat[0]), Length(Mat)]));
  PrintKV('result', 'OK');
end.