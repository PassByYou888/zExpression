program _01_BasicEvaluator;
{$mode delphi}
{$H+}

uses
  SysUtils, Variants, ExpressionDemo.Kit;

begin
  Banner('zExpression Demo 01 - Basic Evaluator',
    'Arithmetic, precedence, built-in math, logic and string values');

  PrintExpr('arithmetic', '1 + 2 * 3');
  PrintExpr('parentheses', '(1 + 2) * 3');
  PrintExpr('power', '2^10');
  PrintExpr('integer division', '17 div 5');
  PrintExpr('modulo', '17 mod 5');
  PrintExpr('math functions', 'Sin(PI / 2) * 10 + Sqrt(144) + Max(3, 9, 4)');
  PrintExpr('power function', 'Power(2, 8)');
  PrintExpr('clamp', 'Clamp(120, 0, 100)');
  PrintExpr('boolean logic', 'IfThen(3 < 5, 10, 20)');
  PrintExpr('string result', 'IfThen(3 < 5, ''pass'', ''fail'')');
  PrintExpr('string concatenation', '''zExpr'' + ''ession''');
  PrintExpr('nested functions', 'Max(Min(100, 75), Sqrt(16) * 3)');

  WriteLn;
  PrintKV('cached evaluation', 'compiled OpCode cache is enabled');
  PrintKV('text styles', 'tsPascal, tsC and tsText are supported');
  PrintKV('result', 'OK');
end.