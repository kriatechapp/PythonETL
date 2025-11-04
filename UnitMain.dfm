object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'ETL Speed Test'
  ClientHeight = 300
  ClientWidth = 700
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Segoe UI'
  OldCreateOrder = False
  DesignSize = (
    700
    300)
  PixelsPerInch = 96
  TextHeight = 13
  object BtnRun: TButton
    Left = 16
    Top = 16
    Width = 120
    Height = 32
    Caption = 'Iniciar ETL'
    TabOrder = 0
    OnClick = BtnRunClick
  end
  object MemoLog: TMemo
    Left = 16
    Top = 64
    Width = 480
    Height = 216
    Lines.Strings = (
      'MemoLog')
    TabOrder = 1
  end
  object ProgressBar1: TProgressBar
    Left = 504
    Top = 64
    Width = 168
    Height = 24
    TabOrder = 2
  end
  object StringGrid1: TStringGrid
    Left = 504
    Top = 104
    Width = 168
    Height = 176
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goColSizing]
    TabOrder = 3
  end
end
