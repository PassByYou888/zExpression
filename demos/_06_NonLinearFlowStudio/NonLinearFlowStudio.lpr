program NonLinearFlowStudio;
{$mode delphi}
{$H+}

{$IFDEF UNIX}
{$IFDEF UseCThreads}
uses cthreads,
{$ENDIF}
{$ENDIF}
uses
  Interfaces, Forms, NonLinearFlowStudioMain;

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Title := 'zExpression Non-Linear Flow Studio';
  Application.Initialize;
  Application.CreateForm(TFlowStudioForm, FlowStudioForm);
  Application.Run;
end.