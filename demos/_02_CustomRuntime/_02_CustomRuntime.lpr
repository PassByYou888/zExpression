program _02_CustomRuntime;
{$mode delphi}
{$H+}

uses
  SysUtils, Variants,
  Z.Core, Z.OpCode, Z.Expression, ExpressionDemo.Kit;

type
  TApplicationRuntime = class(TOpCustomRunTime)
  private
    FX, FY: Double;
  public
    constructor Create;
    function op_x(var OP_Param: TOpParam): Variant;
    function op_y(var OP_Param: TOpParam): Variant;
    function op_double(var OP_Param: TOpParam): Variant;
    function op_sum(var OP_Param: TOpParam): Variant;
    function op_clamp(var OP_Param: TOpParam): Variant;
    property X: Double read FX write FX;
    property Y: Double read FY write FY;
  end;

constructor TApplicationRuntime.Create;
begin
  inherited Create;
  FX := 10;
  FY := 10;
  RegOpM('x', 'x: current host variable X', op_x);
  RegOpM('y', 'y: current host variable Y', op_y);
  RegOpM('double', 'double(v): multiply host value by two', op_double);
  RegOpM('sum', 'sum(v1,v2,...): sum all arguments', op_sum);
  RegOpM('clamp_value', 'clamp_value(v,lo,hi): clamp a value', op_clamp);
end;

function TApplicationRuntime.op_x(var OP_Param: TOpParam): Variant;
begin
  Result := FX;
end;

function TApplicationRuntime.op_y(var OP_Param: TOpParam): Variant;
begin
  Result := FY;
end;

function TApplicationRuntime.op_double(var OP_Param: TOpParam): Variant;
begin
  if Length(OP_Param) < 1 then
    Exit(Null);
  Result := Double(OP_Param[0]) * 2;
end;

function TApplicationRuntime.op_sum(var OP_Param: TOpParam): Variant;
var
  i: Integer;
  S: Double;
begin
  S := 0;
  for i := 0 to Length(OP_Param) - 1 do
    S := S + Double(OP_Param[i]);
  Result := S;
end;

function TApplicationRuntime.op_clamp(var OP_Param: TOpParam): Variant;
var
  V, Lo, Hi: Double;
begin
  if Length(OP_Param) < 3 then
    Exit(Null);
  V := Double(OP_Param[0]);
  Lo := Double(OP_Param[1]);
  Hi := Double(OP_Param[2]);
  if V < Lo then
    V := Lo
  else if V > Hi then
    V := Hi;
  Result := V;
end;

procedure EvalWith(const RT: TApplicationRuntime; const LabelText, Expr: string);
begin
  PrintKV(LabelText, Expr + '  =>  ' + VText(EvaluateExpressionValue(True, Expr, RT)));
end;

var
  RT: TApplicationRuntime;
begin
  Banner('zExpression Demo 02 - Custom Runtime Functions',
    'Host variables and method callbacks registered with TOpCustomRunTime');

  RT := TApplicationRuntime.Create;
  try
    EvalWith(RT, 'host variables', 'x * 2 + y');
    EvalWith(RT, 'host method', 'double(x) + sum(1, 2, 3, 4)');
    EvalWith(RT, 'custom clamp', 'clamp_value(125, 0, 100)');
    EvalWith(RT, 'mixed built-ins', 'Max(x, y, 7) + double(4)');
    EvalWith(RT, 'nested calls', 'sum(double(x), clamp_value(y + 50, 0, x))');

    RT.X := 50;
    RT.Y := 25;
    WriteLn;
    WriteLn('Host variables changed to x=50, y=25; cached expressions are re-evaluated:');
    EvalWith(RT, 'cached expression', 'x * 2 + y');
    EvalWith(RT, 'cached method', 'double(x) + sum(1, 2, 3, 4)');
    PrintKV('result', 'OK');
  finally
    RT.Free;
  end;
end.