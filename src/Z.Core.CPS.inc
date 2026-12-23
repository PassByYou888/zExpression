(*
MIT License

Copyright (c) 2026 by.LaoZhang qq600585

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*)
{ ****************************************************************************** }
{ * CPS tool                                                                   * }
{ ****************************************************************************** }
procedure TCPS_Tool.Reset;
begin
  First_Caller_Time := 0;
  Last_Begin_Caller_Time := 0;
  Last_End_Caller_Time := 0;
  Last_Analysis_Time := 0;
  Caller_Num := 0;
  CPS := 0;
  CPU_Time := 0;
end;

procedure TCPS_Tool.Begin_Caller;
begin
  Last_Begin_Caller_Time := GetTimeTick;
  if First_Caller_Time = 0 then
      First_Caller_Time := Last_Begin_Caller_Time;
  if Last_End_Caller_Time = 0 then
      Last_End_Caller_Time := Last_Begin_Caller_Time;
  if Last_Analysis_Time = 0 then
      Last_Analysis_Time := Last_Begin_Caller_Time;
end;

procedure TCPS_Tool.End_Caller;
var
  f: Double;
begin
  Last_End_Caller_Time := GetTimeTick();
  if First_Caller_Time = 0 then
      First_Caller_Time := Last_End_Caller_Time;
  if Last_Begin_Caller_Time = 0 then
      Last_Begin_Caller_Time := Last_End_Caller_Time;
  if Last_Analysis_Time = 0 then
      Last_Analysis_Time := Last_End_Caller_Time;

  Inc(Caller_Num);

  if (Last_End_Caller_Time - Last_Analysis_Time) > 1000 then
    begin
      f := (Last_End_Caller_Time - Last_Analysis_Time) * 0.001;
      CPS := Caller_Num / f;
      Caller_Num := 0;
      Last_Analysis_Time := Last_End_Caller_Time;
    end;

  CPU_Time := Max(Last_End_Caller_Time - Last_Begin_Caller_Time, CPU_Time);
end;
