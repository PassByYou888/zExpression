program ExpressionInspector;
{$mode delphi}
{$H+}

{$IFDEF UNIX}
{$IFDEF UseCThreads}
uses cthreads,
{$ENDIF}
{$ENDIF}
uses
  Interfaces, Forms, ExpressionInspectorMain;

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Title := 'zExpression Inspector';
  Application.Initialize;
  Application.CreateForm(TExpressionInspectorForm, ExpressionInspectorForm);
  Application.Run;
end.