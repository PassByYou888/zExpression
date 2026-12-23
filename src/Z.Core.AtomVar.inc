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
function TAtomVar<T_>.GetValue: T_;
begin
  FCritical.Acquire;
  Result := FValue__;
  FCritical.Release;
end;

procedure TAtomVar<T_>.SetValue(const Value_: T_);
begin
  FCritical.Acquire;
  FValue__ := Value_;
  FCritical.Release;
end;

function TAtomVar<T_>.GetValueP: PT_;
begin
  Result := @FValue__;
end;

constructor TAtomVar<T_>.Create(Value_: T_);
begin
  inherited Create;
  FValue__ := Value_;
  FCritical := TCritical.Create(ClassName + '.Critical');
end;

destructor TAtomVar<T_>.Destroy;
begin
  FCritical.Free;
  inherited Destroy;
end;

function TAtomVar<T_>.Lock: T_;
begin
  FCritical.Acquire;
  Result := FValue__;
end;

function TAtomVar<T_>.LockP: PT_;
begin
  FCritical.Acquire;
  Result := @FValue__;
end;

procedure TAtomVar<T_>.UnLock(const Value_: T_);
begin
  FValue__ := Value_;
  FCritical.Release;
end;

procedure TAtomVar<T_>.UnLock(const Value_: PT_);
begin
  FValue__ := Value_^;
  FCritical.Release;
end;

procedure TAtomVar<T_>.UnLock();
begin
  FCritical.Release;
end;
