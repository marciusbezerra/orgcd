unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, MPlayer, DB, StdCtrls, Grids, DBGrids, JvExDBGrids,
  JvDBGrid, JvMemoryDataset, Mask, JvExMask, JvToolEdit, JvBaseDlg,
  JvSHFileOperation, JvComponentBase, JvSerialMaker, Gauges, shellapi;

type
  TfmMain = class(TForm)
    me: TJvMemoryData;
    JvDBGrid1: TJvDBGrid;
    Panel1: TPanel;
    Button1: TButton;
    Button2: TButton;
    Panel2: TPanel;
    meArquivo: TStringField;
    meFormato: TStringField;
    ds: TDataSource;
    meExcluir: TStringField;
    edDir: TJvDirectoryEdit;
    Label1: TLabel;
    meTamanho: TIntegerField;
    meNomeLimpo: TStringField;
    Button4: TButton;
    Button5: TButton;
    meCRC: TStringField;
    Button6: TButton;
    pb: TGauge;
    MediaPlayer1: TMediaPlayer;
    procedure Button6Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure JvDBGrid1TitleBtnClick(Sender: TObject; ACol: Integer;
      Field: TField);
    procedure JvDBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure Button1Click(Sender: TObject);
    procedure JvDBGrid1EditButtonClick(Sender: TObject);
  private
    procedure ProcRepCRC;
    procedure ProcRepNomLimpo;
    procedure Add(Tipo: string);
    procedure ProcRepTam;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fmMain: TfmMain;

implementation

//uses CRC;

{$R *.dfm}

type
  Long = record
    LoWord: Word;
    HiWord: Word;
  end;

const
  CRCPOLY = $EDB88320;

var
  CRCTable: array[0..512] Of Longint;

procedure BuildCRCTable;
var
  i, j: Word;
  r: Longint;
begin
  FillChar(CRCTable, SizeOf(CRCTable), 0);
  for i := 0 to 255 do
  begin
    r := i shl 1;
    for j := 8 downto 0 do
      if (r and 1) <> 0 then
        r := (r Shr 1) xor CRCPOLY
      else
        r := r shr 1;
    CRCTable[i] := r;
   end;
end;

function RecountCRC(b: byte; CrcOld: Longint): Longint;
begin
  RecountCRC := CRCTable[byte(CrcOld xor Longint(b))] xor ((CrcOld shr 8) and $00FFFFFF)
end;

function HextW(w: Word): string;
const
  h: array[0..15] Of char = '0123456789ABCDEF';
begin
  HextW := '';
  HextW := h[Hi(w) shr 4] + h[Hi(w) and $F] + h[Lo(w) shr 4]+h[Lo(w) and $F];
end;

function HextL(l: Longint): string;
begin
  with Long(l) do
    HextL := HextW(HiWord) + HextW(LoWord);
end;

function GetCRC32(FileName: string): string;
var
  Buffer: PChar;
  f: File of Byte;
  b: array[0..255] of Byte;
  CRC: Longint;
  e, i: Integer;
begin
  BuildCRCTable;
  CRC := $FFFFFFFF;
  AssignFile(F, FileName);
  FileMode := 0;
  Reset(F);
  GetMem(Buffer, SizeOf(B));
  repeat
    FillChar(b, SizeOf(b), 0);
    BlockRead(F, b, SizeOf(b), e);
    for i := 0 to (e-1) do
     CRC := RecountCRC(b[i], CRC);
  until (e < 255) or (IOresult <> 0);
  FreeMem(Buffer, SizeOf(B));
  CloseFile(F);
  CRC := Not CRC;
  Result := '$' + HextL(CRC);
end;

function RemoveAcentos(Str:String): String;

const
  ComAcento = '‡‚ÍÙ˚„ı·ÈÌÛ˙Á¸¿¬ ‘€√’¡…Õ”⁄«‹';
  SemAcento = 'aaeouaoaeioucuAAEOUAOAEIOUCU';
var
 x : Integer;
begin
  for x := 1 to Length(Str) do begin
    if Pos(Str[x],ComAcento)<>0 Then begin
    Str[x] := SemAcento[Pos(Str[x],ComAcento)];
    end;
  end;
  Result := Str;
end;

function RemoveVersao(Musica, CaracIni, CaracFin: string): string;
var
  PontoIni, PontoFin: Integer;
  MusicaResult: string;
begin
  Musica := Trim(Musica);
  if Musica = '' then begin
    Result := Musica;
    Exit;
  end;
  PontoIni := 1;
  MusicaResult := Musica;
  while PontoIni > 0 do begin
    PontoIni := Pos(CaracIni, Copy(MusicaResult,PontoIni,Length(MusicaResult)-PontoIni));
    if PontoIni > 0 then begin
      PontoFin := Pos(CaracFin, Copy(MusicaResult,PontoIni,length(MusicaResult)));
      if PontoFin > 0 then begin
        Delete(MusicaResult,PontoIni,PontoFin);
        PontoIni := 1;
      end else
        MusicaResult := StringReplace(MusicaResult, CaracIni, '', []);
    end;
  end;
  Result := MusicaResult;
end;

function RemoveExtensao(Arquivo: string): string;
begin
  Result := ChangeFileExt(Arquivo,'');
end;

function RemoveEspeciais(Musica, Possiveis: string): string;
var
  i: Integer;
begin
  Result := Musica;
  i := 1;
  while i <= Length(Result) do begin
    if Pos(AnsiUpperCase(Result[i]),AnsiUpperCase(Possiveis)) <= 0 then
      Result := StringReplace(Result,Result[i],'',[rfReplaceAll,rfIgnoreCase])
    else
      Inc(i);
  end;
  Result := StringReplace(Result,'  ',' ', [rfReplaceAll]);
  Result := Trim(Result);
end;


procedure TfmMain.Button1Click(Sender: TObject);
begin
  edDir.Text := Trim(eddir.Text);
  if edDir.Text[Length(edDir.Text)] <> '\' then
    edDir.Text := edDir.Text + '\';
  me.EmptyTable;
  Add('*.mp3'); Add('*.wma');
  Add('*.wav'); Add('*.mid*');
end;

procedure TfmMain.Button2Click(Sender: TObject);
begin
  me.DisableControls;
  try
    me.First;
    while not me.Eof do begin
      if meExcluir.AsString = 'SIM' then
        if not DeleteFile(edDir.Text + meArquivo.AsString) then
          raise exception.Create('N„o foi possÌvel excluir ' + edDir.Text + meArquivo.AsString);
      me.Next;
    end;
    Button1Click(Self)
  finally
    me.EnableControls;
  end;
end;

procedure TfmMain.Button4Click(Sender: TObject);
begin
  ProcRepTam;
end;

procedure TfmMain.Button5Click(Sender: TObject);
begin
  ProcRepNomLimpo;
end;

procedure TfmMain.Button6Click(Sender: TObject);
begin
  ProcRepCRC;
end;

procedure TfmMain.JvDBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  if meExcluir.AsString = 'SIM' then begin
    JvDBGrid1.Canvas.Brush.Color := clRed;
    JvDBGrid1.Canvas.Font.Color := clWhite;
    JvDBGrid1.Canvas.Font.Style := [fsBold];
  end;
  JvDBGrid1.DefaultDrawColumnCell(Rect,DataCol,Column,state);
end;

procedure TfmMain.JvDBGrid1TitleBtnClick(Sender: TObject; ACol: Integer;
  Field: TField);
begin
  me.SortOnFields(Field.FieldName,true,JvDBGrid1.SortMarker=smDown);
end;

procedure TfmMain.ProcRepTam;
var
  antTam: Integer;
begin
  antTam := 0;
  with me do begin
    SortOnFields('Tamanho',true);
    First;
    while not eof do begin
      if antTam = meTamanho.AsInteger then begin
        Edit;
        meExcluir.AsString := 'SIM';
        Post;
      end;
      antTam := meTamanho.AsInteger;
      next;
    end;
  end;
end;

procedure TfmMain.ProcRepNomLimpo;
var
  antNom: String;
begin
  antNom := '';
  with me do begin
    SortOnFields('NomeLimpo',true);
    First;
    while not eof do begin
      if antNom = meNomeLimpo.AsString then begin
        Edit;
        meExcluir.AsString := 'SIM';
        Post;
      end;
      antNom := meNomeLimpo.AsString;
      next;
    end;
  end;
end;

procedure TfmMain.ProcRepCRC;
var
  antCRC: String;
begin
  with me do begin
    pb.MaxValue := RecordCount;
    pb.Progress := 0;
    First;
    while not eof do begin
      Edit;
      meCRC.AsString := GetCRC32(edDir.Text + meArquivo.AsString);
      Post;
      pb.Progress := pb.Progress + 1;
      next;
    end;
    antCRC := '';
    SortOnFields('CRC',true);
    pb.Progress := 0;
    First;
    while not eof do begin
      pb.Progress := pb.Progress + 1;
      if antCRC = meCRC.AsString then begin
        Edit;
        meExcluir.AsString := 'SIM';
        Post;
      end;
      antCRC := meCRC.AsString;
      next;
    end;
    pb.Progress := 0;
  end;
end;

procedure TfmMain.Add(Tipo: string);
var
  searchResult: TSearchRec;
  NomeLimpo: String;
begin
  if FindFirst(edDir.Text + Tipo, faArchive, searchResult) = 0 then
  begin
    me.open;
    repeat
      // Only show directories
      with me do
      begin
        Append;
        meArquivo.AsString := AnsiUpperCase(searchResult.Name);
        meTamanho.AsInteger := searchResult.Size;
        meExcluir.AsString := 'N√O';
        meFormato.AsString := StringReplace(UpperCase(ExtractFileExt(meArquivo.AsString)),'.','',[]);
        NomeLimpo := RemoveAcentos(meArquivo.AsString);
        NomeLimpo := RemoveVersao(NomeLimpo,'(',')');
        NomeLimpo := RemoveVersao(NomeLimpo,'[',']');
        NomeLimpo := RemoveVersao(NomeLimpo,'[',']');
        NomeLimpo := RemoveExtensao(NomeLimpo);
        NomeLimpo := RemoveEspeciais(NomeLimpo,'ABCDEFGHIJKLMNOPQRSTUVWXYZ -');
        meNomeLimpo.AsString := NomeLimpo;
        Post;
      end;
    until FindNext(searchResult) <> 0;
    FindClose(searchResult);
  end;
end;

procedure TfmMain.JvDBGrid1EditButtonClick(Sender: TObject);
begin
//  MediaPlayer1.Close;
//  MediaPlayer1.FileName := eddir.Text + meArquivo.AsString;
//  MediaPlayer1.Open;
//  MediaPlayer1.Play;
  ShellExecute(Handle,
    'open',
    pchar(edDir.Text + meArquivo.AsString),
    '',
    '',
    SW_NORMAL);
end;

end.
