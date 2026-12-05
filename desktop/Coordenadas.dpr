program Coordenadas;
{$APPTYPE CONSOLE}
uses System.SysUtils, System.Math;
function Coordinate(Axis: Integer; AX, AY, BX, BY, X, Y: Double): Double; cdecl;
  external 'placa.dll' name 'coordinate';
function ReadMM(const Prompt: string): Double;
var S: string;
begin
  repeat
    Write(Prompt, ' (mm): ');
    if Eof(Input) then Halt(1);
    ReadLn(S);
    if TryStrToFloat(StringReplace(Trim(S), ',', '.', [rfReplaceAll]), Result,
      TFormatSettings.Invariant) then
      if not IsNan(Result) and not IsInfinite(Result) then Exit;
    WriteLn('Informe um numero finito.');
  until False;
end;
var AX, AY, BX, BY, CX, CY, X, Y: Double;
begin
  WriteLn('Pontos nominais A(20,20), B(80,20), C(50,40) em mm.');
  AX := ReadMM('A medido X'); AY := ReadMM('A medido Y');
  BX := ReadMM('B medido X'); BY := ReadMM('B medido Y');
  CX := ReadMM('C de referencia X'); CY := ReadMM('C de referencia Y');
  X := Coordinate(0, AX, AY, BX, BY, 50, 40);
  Y := Coordinate(1, AX, AY, BX, BY, 50, 40);
  if IsNan(X) or IsNan(Y) then begin
    WriteLn('Calibracao invalida. Separe A e B.'); Halt(1);
  end;
  WriteLn(Format('C previsto (%.3f, %.3f) mm', [X,Y]));
  WriteLn(Format('Desvio %.3f mm', [Hypot(X-CX,Y-CY)]));
end.
