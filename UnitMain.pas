unit UnitMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ComCtrls, Vcl.Grids, System.Diagnostics, System.IOUtils, System.JSON;

type
  TForm1 = class(TForm)
    BtnRun: TButton;
    MemoLog: TMemo;
    ProgressBar1: TProgressBar;
    StringGrid1: TStringGrid;
    procedure BtnRunClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    procedure RunPythonETL;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  StringGrid1.RowCount := 1;
  StringGrid1.ColCount := 4;
  StringGrid1.Cells[0,0] := 'ID';
  StringGrid1.Cells[1,0] := 'Nome';
  StringGrid1.Cells[2,0] := 'Idade';
  StringGrid1.Cells[3,0] := 'Salário';
  ProgressBar1.Min := 0;
  ProgressBar1.Max := 100;
  ProgressBar1.Position := 0;
end;

procedure TForm1.BtnRunClick(Sender: TObject);
begin
  MemoLog.Lines.Clear;
  MemoLog.Lines.Add('🚀 Iniciando processamento de 900.000 registros...');
  RunPythonETL;
end;

procedure TForm1.RunPythonETL;
var
  PythonExe, ScriptPath, OutputFile, ProgressFile: string;
  Stopwatch: TStopwatch;
  JSONText: string;
  JSONObject: TJSONObject;
  SI: TStartupInfo;
  PI: TProcessInformation;
  WaitResult: DWORD;
  ProgressStr: string;
  ProgressValue: Integer;
  i: Integer;
  Lines: TStringList;
begin
  PythonExe := 'C:\\Users\\Renato\\bin\\PythonETL_max\\python.exe';
  ScriptPath := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'etl_speedtest.py';
  OutputFile := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'output.json';
  ProgressFile := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'progress.txt';

  if not FileExists(ScriptPath) then
  begin
    MemoLog.Lines.Add('❌ Script Python não encontrado: ' + ScriptPath);
    Exit;
  end;

  // Remove arquivos antigos se existirem
  if FileExists(OutputFile) then DeleteFile(OutputFile);
  if FileExists(ProgressFile) then DeleteFile(ProgressFile);

  Stopwatch := TStopwatch.StartNew;

  ZeroMemory(@SI, SizeOf(SI));
  SI.cb := SizeOf(SI);
  ZeroMemory(@PI, SizeOf(PI));

  if CreateProcess(nil, PChar(PythonExe + ' "' + ScriptPath + '" "' + OutputFile + '" "' + ProgressFile + '"'),
    nil, nil, False, CREATE_NO_WINDOW, nil, nil, SI, PI) then
  begin
    // Enquanto o processo Python estiver rodando, vamos checar o arquivo de progresso
    repeat
      WaitResult := WaitForSingleObject(PI.hProcess, 200); // espera 200ms
      if FileExists(ProgressFile) then
      begin
        try
          ProgressStr := TFile.ReadAllText(ProgressFile, TEncoding.UTF8);
          ProgressValue := StrToIntDef(Trim(ProgressStr), -1);
          if (ProgressValue >= 0) and (ProgressValue <= 100) then
          begin
            ProgressBar1.Position := ProgressValue;
            MemoLog.Lines.Add('Progresso: ' + IntToStr(ProgressValue) + '%');
            Application.ProcessMessages;
          end;
        except
          // ignora erros de leitura
          end;
      end;
    until WaitResult = WAIT_OBJECT_0;

    CloseHandle(PI.hProcess);
    CloseHandle(PI.hThread);
  end
  else
  begin
    MemoLog.Lines.Add('❌ Erro ao iniciar Python. Verifique o PATH.');
    Exit;
  end;

  Stopwatch.Stop;

  if not FileExists(OutputFile) then
  begin
    MemoLog.Lines.Add('❌ Arquivo JSON não encontrado.');
    Exit;
  end;

  JSONText := TFile.ReadAllText(OutputFile, TEncoding.UTF8);
  JSONObject := TJSONObject.ParseJSONValue(JSONText) as TJSONObject;

  if JSONObject <> nil then
  begin
    MemoLog.Lines.Add('✅ Registros processados: ' + JSONObject.GetValue('total').Value);
    MemoLog.Lines.Add('⚙️ Tempo total (Python): ' + JSONObject.GetValue('tempo_python').Value + ' segundos');
    MemoLog.Lines.Add('⏱️ Tempo total (Delphi medido): ' + FormatFloat('0.00', Stopwatch.Elapsed.TotalSeconds) + ' segundos');
    // opcional: ler amostra do arquivo (mas aqui só mostra resumo)
  end;

  JSONObject.Free;
end;

end.
