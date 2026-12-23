program _08_ThreadedWorkers;
{$mode delphi}
{$H+}

uses
  SysUtils, Variants, Classes,
  Z.Core, Z.Parsing, Z.OpCode, Z.Expression, ExpressionDemo.Kit;

type
  TMainHost = class;

  PJob = ^TJob;
  TJob = record
    Id: Integer;
    WorkerId: Integer;
    DelayMs: Integer;
    Expr: string;
    Expected: Double;
    Value: Variant;
  end;

  TWorkerThread = class(TThread)
  private
    FJob: PJob;
    FPost: TThreadPost;
    FHost: TMainHost;
  protected
    procedure Execute; override;
  public
    constructor Create(AJob: PJob; APost: TThreadPost; AHost: TMainHost);
  end;

  TMainHost = class
  public
    Pending: Integer;
    Completed: Integer;
    Matches: Integer;
    procedure DeliverJob(Data1: Pointer);
  end;

constructor TWorkerThread.Create(AJob: PJob; APost: TThreadPost; AHost: TMainHost);
begin
  FJob := AJob;
  FPost := APost;
  FHost := AHost;
  inherited Create(False);
end;

procedure TWorkerThread.Execute;
var
  V: Variant;
begin
  Sleep(FJob^.DelayMs);
  V := EvaluateExpressionValue(False, FJob^.Expr);
  FJob^.Value := V;
  FPost.PostM2(Pointer(FJob), FHost.DeliverJob);
end;

procedure TMainHost.DeliverJob(Data1: Pointer);
var
  Job: PJob;
  V: Double;
  Match: Boolean;
begin
  Job := PJob(Data1);
  Inc(Completed);
  V := Double(Job^.Value);
  Match := Abs(V - Job^.Expected) < 0.0001;
  if Match then
    Inc(Matches);
  WriteLn(Format('  CALLBACK job #%d (worker %d, %d ms) : %s => %s [%s]',
    [Job^.Id, Job^.WorkerId, Job^.DelayMs, Job^.Expr, VText(Job^.Value),
     BoolToStr(Match, 'PASS', 'FAIL')]));
  Dispose(Job);
  Dec(Pending);
end;

var
  Host: TMainHost;
  MainPost: TThreadPost;
  Workers: array[0..5] of TWorkerThread;
  Job: PJob;
  i, Loops: Integer;
  AllOK: Boolean;
  ResultText: string;

  procedure Launch(Idx, WorkerId, DelayMs: Integer; const Expr: string; Expected: Double);
  begin
    New(Job);
    Job^.Id := Idx;
    Job^.WorkerId := WorkerId;
    Job^.DelayMs := DelayMs;
    Job^.Expr := Expr;
    Job^.Expected := Expected;
    Job^.Value := Null;
    Inc(Host.Pending);
    Workers[Idx] := TWorkerThread.Create(Job, MainPost, Host);
  end;

begin
  Banner('zExpression Demo 08 - Threaded Expression Workers',
    'Worker threads evaluate expressions; results return through a TThreadPost main-loop callback');

  Host := TMainHost.Create;
  Host.Pending := 0;
  Host.Completed := 0;
  Host.Matches := 0;
  MainPost := TThreadPost.Create(0);
  try
    WriteLn('Dispatching 6 background expression jobs...');
    Launch(0, 1, 120, '2^12 + Sqrt(144)', 4108);
    Launch(1, 2, 40,  'Max(3, 9, 4) * Min(3, 9, 4)', 27);
    Launch(2, 3, 80,  'Round(Sin(PI / 2) * 100 + Cos(0) * 25)', 125);
    Launch(3, 4, 20,  'Power(2, 10) + 17 mod 5', 1026);
    Launch(4, 5, 60,  'IfThen(10 > 3, 7 * 8, 0)', 56);
    Launch(5, 6, 100, 'Sqr(9) + Sqrt(81)', 90);

    WriteLn('Main loop drains callbacks with MainPost.Progress(0)...');
    Loops := 0;
    while (Host.Pending > 0) and (Loops < 3000) do
    begin
      MainPost.Progress(0);
      Sleep(5);
      Inc(Loops);
    end;
    MainPost.Progress(0);

    for i := 0 to 5 do
    begin
      Workers[i].WaitFor;
      Workers[i].Free;
    end;

    AllOK := (Host.Completed = 6) and (Host.Matches = 6) and (Host.Pending = 0);
    WriteLn;
    PrintKV('completed jobs', IntToStr(Host.Completed));
    PrintKV('matched expectations', IntToStr(Host.Matches));
    PrintKV('pending jobs', IntToStr(Host.Pending));
    PrintKV('main loop iterations', IntToStr(Loops));
    if AllOK then
      ResultText := 'OK'
    else
      ResultText := 'FAILED';
    PrintKV('result', ResultText);
    if not AllOK then
      Halt(1);
  finally
    MainPost.Free;
    Host.Free;
  end;
end.