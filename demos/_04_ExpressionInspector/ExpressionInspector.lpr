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
  Application.Initialize;
  Application.CreateForm(TExpressionInspectorForm, ExpressionInspectorForm);
  Application.Run;
end.