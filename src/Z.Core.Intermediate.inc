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
{ * Core Object Intermediate Tool                                              * }
{ ****************************************************************************** }
procedure ___Inc_Instance_Num___(const Instance_: string); // null
begin
end;

procedure ___Dec_Instance_Num___(const Instance_: string); // null
begin
end;

constructor TCore_Object_Intermediate.Create;
begin
  inherited Create;
{$IFDEF Intermediate_Instance_Tool}
  Inc_Instance_Num(UnitName + '.pas (' + ClassName + ')');
{$ENDIF Intermediate_Instance_Tool}
end;

destructor TCore_Object_Intermediate.Destroy;
begin
{$IFDEF Intermediate_Instance_Tool}
  Dec_Instance_Num(UnitName + '.pas (' + ClassName + ')');
{$ENDIF Intermediate_Instance_Tool}
  inherited Destroy;
end;

constructor TCore_InterfacedObject_Intermediate.Create;
begin
  inherited Create;
{$IFDEF Intermediate_Instance_Tool}
  Inc_Instance_Num(UnitName + '.pas (' + ClassName + ')');
{$ENDIF Intermediate_Instance_Tool}
end;

destructor TCore_InterfacedObject_Intermediate.Destroy;
begin
{$IFDEF Intermediate_Instance_Tool}
  Dec_Instance_Num(UnitName + '.pas (' + ClassName + ')');
{$ENDIF Intermediate_Instance_Tool}
  inherited Destroy;
end;

constructor TCore_Persistent_Intermediate.Create;
begin
  inherited Create;
{$IFDEF Intermediate_Instance_Tool}
  Inc_Instance_Num(UnitName + '.pas (' + ClassName + ')');
{$ENDIF Intermediate_Instance_Tool}
end;

destructor TCore_Persistent_Intermediate.Destroy;
begin
{$IFDEF Intermediate_Instance_Tool}
  Dec_Instance_Num(UnitName + '.pas (' + ClassName + ')');
{$ENDIF Intermediate_Instance_Tool}
  inherited Destroy;
end;
