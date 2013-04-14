object fmMain: TfmMain
  Left = 180
  Top = 97
  Width = 756
  Height = 572
  Caption = 'Organizador de arquivos de '#225'udio baixadas'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object JvDBGrid1: TJvDBGrid
    Left = 0
    Top = 73
    Width = 748
    Height = 444
    Align = alClient
    DataSource = ds
    TabOrder = 0
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
    OnDrawColumnCell = JvDBGrid1DrawColumnCell
    OnEditButtonClick = JvDBGrid1EditButtonClick
    SortMarker = smUp
    TitleButtons = True
    OnTitleBtnClick = JvDBGrid1TitleBtnClick
    SortedField = 'Arquivo'
    SelectColumnsDialogStrings.Caption = 'Select columns'
    SelectColumnsDialogStrings.RealNamesOption = '[With the real field name]'
    SelectColumnsDialogStrings.OK = '&OK'
    SelectColumnsDialogStrings.NoSelectionWarning = 'At least one column must be visible!'
    EditControls = <>
    RowsHeight = 17
    TitleRowHeight = 17
    Columns = <
      item
        Alignment = taCenter
        Expanded = False
        FieldName = 'Excluir'
        PickList.Strings = (
          'SIM'
          'N'#195'O')
        Title.Alignment = taCenter
        Width = 45
        Visible = True
      end
      item
        Alignment = taCenter
        Expanded = False
        FieldName = 'Formato'
        Title.Alignment = taCenter
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Tamanho'
        Width = 85
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'CRC'
        Width = 93
        Visible = True
      end
      item
        ButtonStyle = cbsEllipsis
        Expanded = False
        FieldName = 'Arquivo'
        Width = 488
        Visible = True
      end>
  end
  object Panel1: TPanel
    Left = 0
    Top = 517
    Width = 748
    Height = 28
    Align = alBottom
    BevelOuter = bvLowered
    TabOrder = 1
    DesignSize = (
      748
      28)
    object pb: TGauge
      Left = 511
      Top = 4
      Width = 226
      Height = 21
      Anchors = [akLeft, akTop, akRight, akBottom]
      ForeColor = clBlue
      Progress = 0
    end
    object Button1: TButton
      Left = 4
      Top = 2
      Width = 75
      Height = 25
      Caption = 'Listar!'
      TabOrder = 0
      OnClick = Button1Click
    end
    object Button2: TButton
      Left = 85
      Top = 2
      Width = 75
      Height = 25
      Caption = 'Excluir'
      TabOrder = 1
      OnClick = Button2Click
    end
    object Button4: TButton
      Left = 167
      Top = 2
      Width = 75
      Height = 25
      Caption = 'Proc Tam.'
      TabOrder = 2
      OnClick = Button4Click
    end
    object Button5: TButton
      Left = 247
      Top = 2
      Width = 98
      Height = 25
      Caption = 'Proc. Nom. Limpo'
      TabOrder = 3
      OnClick = Button5Click
    end
    object Button6: TButton
      Left = 350
      Top = 2
      Width = 75
      Height = 25
      Caption = 'Proc. CRC'
      TabOrder = 4
      OnClick = Button6Click
    end
  end
  object Panel2: TPanel
    Left = 0
    Top = 0
    Width = 748
    Height = 73
    Align = alTop
    TabOrder = 2
    object Label1: TLabel
      Left = 16
      Top = 8
      Width = 109
      Height = 13
      Caption = 'Diret'#243'rio dos arquivos:'
    end
    object edDir: TJvDirectoryEdit
      Left = 16
      Top = 22
      Width = 297
      Height = 21
      DialogKind = dkWin32
      TabOrder = 0
      Text = 'c:\Arquivos de programas\eMule\Incoming'
    end
    object MediaPlayer1: TMediaPlayer
      Left = 317
      Top = 22
      Width = 85
      Height = 21
      VisibleButtons = [btPlay, btPause, btStop]
      TabOrder = 1
    end
  end
  object me: TJvMemoryData
    FieldDefs = <>
    Left = 232
    Top = 200
    object meArquivo: TStringField
      FieldName = 'Arquivo'
      Size = 255
    end
    object meFormato: TStringField
      FieldName = 'Formato'
      Size = 3
    end
    object meTamanho: TIntegerField
      FieldName = 'Tamanho'
      DisplayFormat = '#####,###,##0'
    end
    object meNomeLimpo: TStringField
      DisplayLabel = 'Nome limpo'
      FieldName = 'NomeLimpo'
      Size = 255
    end
    object meExcluir: TStringField
      DisplayLabel = 'Excluir?'
      FieldName = 'Excluir'
      Size = 3
    end
    object meCRC: TStringField
      FieldName = 'CRC'
    end
  end
  object ds: TDataSource
    DataSet = me
    Left = 424
    Top = 352
  end
end
