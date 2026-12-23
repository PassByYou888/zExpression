unit ExpressionDemo.Kit;
{$mode delphi}
{$H+}

interface

uses
  SysUtils, Variants,
  Z.Core, Z.Parsing, Z.Expression, Z.PascalStrings, Z.UnicodeMixedLib;

procedure Banner(const Title, Subtitle: string);
function VText(const V: Variant): string;
procedure PrintExpr(const LabelText, ExpressionText: string);
procedure PrintKV(const Key, Value: string);

implementation

procedure Banner(const Title, Subtitle: string);
begin
  WriteLn('==============================================================');
  WriteLn(' ', Title);
  WriteLn(' ', Subtitle);
  WriteLn('==============================================================');
end;

function VText(const V: Variant): string;
begin
  if VarIsNull(V) or VarIsEmpty(V) then
    Result := '<null>'
  else
    Result := VarToStr(V);
end;

procedure PrintExpr(const LabelText, ExpressionText: string);
var
  V: Variant;
begin
  try
    V := EvaluateExpressionValue(True, ExpressionText);
    WriteLn(Format('%-28s | %-42s => %s', [LabelText, ExpressionText, VText(V)]));
  except
    on E: Exception do
      WriteLn(Format('%-28s | %-42s => ERROR: %s', [LabelText, ExpressionText, E.Message]));
  end;
end;

procedure PrintKV(const Key, Value: string);
begin
  WriteLn(Format('%-28s | %s', [Key, Value]));
end;

end.