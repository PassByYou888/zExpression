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
  Application.Initialize;
  Application.CreateForm(TFlowStudioForm, FlowStudioForm);
  Application.Run;
end.