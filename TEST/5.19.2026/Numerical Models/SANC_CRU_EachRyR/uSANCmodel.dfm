object Form1: TForm1
  Left = 0
  Top = 0
  Margins.Left = 7
  Margins.Top = 7
  Margins.Right = 7
  Margins.Bottom = 7
  Caption = 'SANC model with CRUs of various sizes'
  ClientHeight = 1236
  ClientWidth = 1771
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -17
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poDesigned
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 144
  TextHeight = 21
  object Label9: TLabel
    Left = 841
    Top = 427
    Width = 91
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Bin, mkm = '
  end
  object Label10: TLabel
    Left = 607
    Top = 391
    Width = 62
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Mean = '
  end
  object Label11: TLabel
    Left = 859
    Top = 391
    Width = 38
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'SD= '
  end
  object Label43: TLabel
    Left = 6
    Top = 1159
    Width = 133
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Output root folder'
  end
  object Label45: TLabel
    Left = 91
    Top = 1122
    Width = 69
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Subfolder'
  end
  object Label46: TLabel
    Left = 607
    Top = 422
    Width = 57
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'MaxY ='
  end
  object Label47: TLabel
    Left = 812
    Top = 1044
    Width = 85
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'CL Mean = '
  end
  object Label48: TLabel
    Left = 820
    Top = 1084
    Width = 61
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'CL SD= '
  end
  object Label41: TLabel
    Left = 34
    Top = 1190
    Width = 98
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Output folder'
  end
  object Label28: TLabel
    Left = 1120
    Top = 711
    Width = 89
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Scaling Y = '
  end
  object Label16: TLabel
    Left = 1086
    Top = 7
    Width = 152
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'dSTORM distribution'
  end
  object Label23: TLabel
    Left = 1304
    Top = 6
    Width = 132
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Model distribution'
  end
  object Label17: TLabel
    Left = 1117
    Top = 680
    Width = 196
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'S_cell_mkm2 in dSTORM='
  end
  object Label31: TLabel
    Left = 1304
    Top = 58
    Width = 93
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Total RyRs='
  end
  object Label25: TLabel
    Left = 1304
    Top = 35
    Width = 95
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Total CRUs='
  end
  object Label42: TLabel
    Left = 1304
    Top = 79
    Width = 110
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Average CRU='
  end
  object Label21: TLabel
    Left = 1086
    Top = 110
    Width = 81
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'RyR/um2='
  end
  object Label22: TLabel
    Left = 1089
    Top = 62
    Width = 93
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Total RyRs='
  end
  object Label36: TLabel
    Left = 1088
    Top = 39
    Width = 95
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Total CRUs='
  end
  object Label40: TLabel
    Left = 1088
    Top = 83
    Width = 110
    Height = 21
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Average CRU='
  end
  object Label53: TLabel
    Left = 1304
    Top = 106
    Width = 81
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'RyR/um2='
  end
  object Label54: TLabel
    Left = 591
    Top = 600
    Width = 87
    Height = 21
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Bin(#RyRs)'
  end
  object Button9: TButton
    Left = 571
    Top = 480
    Width = 225
    Height = 38
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Calculate NND histogram'
    TabOrder = 0
    OnClick = Button9Click
  end
  object Chart1: TChart
    Left = 576
    Top = 7
    Width = 498
    Height = 376
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Legend.Visible = False
    Title.Font.Style = [fsBold]
    Title.Text.Strings = (
      'CRU statistics')
    Title.Visible = False
    View3D = False
    View3DOptions.FontZoom = 151
    TabOrder = 1
    DefaultCanvas = 'TGDIPlusCanvas'
    ColorPaletteIndex = 13
    object Series1: TBarSeries
      HoverElement = []
      Marks.Visible = False
      XValues.Name = 'X'
      XValues.Order = loAscending
      YValues.Name = 'Bar'
      YValues.Order = loNone
    end
  end
  object Edit7: TEdit
    Left = 937
    Top = 427
    Width = 110
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 2
    Text = '0.1'
  end
  object Edit8: TEdit
    Left = 677
    Top = 385
    Width = 137
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 3
    Text = 'Edit8'
  end
  object Edit9: TEdit
    Left = 913
    Top = 385
    Width = 136
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 4
    Text = 'Edit9'
  end
  object Button13: TButton
    Left = 828
    Top = 476
    Width = 225
    Height = 37
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Copy EMF histo to Clipboard'
    TabOrder = 5
    OnClick = Button13Click
  end
  object Memo4: TMemo
    Left = 12
    Top = 721
    Width = 537
    Height = 386
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Lines.Strings = (
      'Memo4')
    TabOrder = 6
  end
  object Edit31: TEdit
    Left = 175
    Top = 1153
    Width = 1356
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 7
    Text = 'C:\Users\Public\test'
  end
  object Edit33: TEdit
    Left = 174
    Top = 1121
    Width = 313
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 8
    Text = '1'
  end
  object Chart2: TChart
    Left = 574
    Top = 651
    Width = 495
    Height = 376
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Legend.Visible = False
    Title.ChildLayout = slLeftRight
    Title.Font.Style = [fsBold]
    Title.Text.Strings = (
      'Intervalogram')
    Title.Visible = False
    View3D = False
    View3DOptions.FontZoom = 151
    TabOrder = 9
    DefaultCanvas = 'TGDIPlusCanvas'
    ColorPaletteIndex = 13
    object Series2: TLineSeries
      HoverElement = [heCurrent]
      Brush.BackColor = clDefault
      Pointer.InflateMargins = True
      Pointer.Style = psRectangle
      XValues.Name = 'X'
      XValues.Order = loAscending
      YValues.Name = 'Y'
      YValues.Order = loNone
    end
  end
  object Edit34: TEdit
    Left = 677
    Top = 418
    Width = 137
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 10
    Text = '350'
  end
  object CheckBox11: TCheckBox
    Left = 675
    Top = 451
    Width = 122
    Height = 24
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    Caption = 'Y autoscale'
    Checked = True
    State = cbChecked
    TabOrder = 11
  end
  object Edit35: TEdit
    Left = 900
    Top = 1038
    Width = 138
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 12
    Text = 'Edit35'
  end
  object Edit36: TEdit
    Left = 895
    Top = 1081
    Width = 138
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 13
    Text = 'Edit36'
  end
  object GroupBox1: TGroupBox
    Left = 269
    Top = 16
    Width = 287
    Height = 367
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Set cell size and CRUs'
    Color = clSkyBlue
    ParentBackground = False
    ParentColor = False
    TabOrder = 14
    object Label7: TLabel
      Left = 6
      Top = 151
      Width = 173
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Loaded CRU model file:'
    end
    object Label8: TLabel
      Left = 5
      Top = 171
      Width = 38
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'None'
    end
    object Label4: TLabel
      Left = 5
      Top = 94
      Width = 167
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'New CRU Model Name'
    end
    object Label32: TLabel
      Left = 9
      Top = 29
      Width = 77
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'L_Cell, um'
    end
    object Label52: TLabel
      Left = 9
      Top = 60
      Width = 80
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'R_Cell, um'
    end
    object Button7: TButton
      Left = 8
      Top = 197
      Width = 93
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Save CRUs'
      TabOrder = 0
      OnClick = Button7Click
    end
    object Button8: TButton
      Left = 111
      Top = 197
      Width = 115
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Load CRUs'
      TabOrder = 1
      OnClick = Button8Click
    end
    object Edit39: TEdit
      Left = 171
      Top = 243
      Width = 109
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 2
      Text = '67.65'
    end
    object Edit4: TEdit
      Left = 5
      Top = 118
      Width = 275
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 3
      Text = 'Model1'
    end
    object CheckBox7: TCheckBox
      Left = 12
      Top = 322
      Width = 181
      Height = 17
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Random Rototation'
      Checked = True
      State = cbChecked
      TabOrder = 4
    end
    object Edit42: TEdit
      Left = 95
      Top = 26
      Width = 110
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 5
      Text = '54'
    end
    object Edit43: TEdit
      Left = 95
      Top = 59
      Width = 110
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 6
      Text = '3.5'
    end
    object CheckBox1: TCheckBox
      Left = 12
      Top = 248
      Width = 147
      Height = 17
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Fix RyRs/um2 ='
      Checked = True
      State = cbChecked
      TabOrder = 7
    end
    object CheckBox3: TCheckBox
      Left = 12
      Top = 295
      Width = 213
      Height = 17
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Show CRU fine structure'
      Checked = True
      State = cbChecked
      TabOrder = 8
    end
  end
  object GroupBox3: TGroupBox
    Left = 269
    Top = 391
    Width = 280
    Height = 316
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Repulsion'
    Color = clAqua
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentBackground = False
    ParentColor = False
    ParentFont = False
    TabOrder = 15
    object Label33: TLabel
      Left = 32
      Top = 93
      Width = 60
      Height = 19
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Strength'
    end
    object Label34: TLabel
      Left = 27
      Top = 245
      Width = 43
      Height = 19
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Step#'
    end
    object Label35: TLabel
      Left = 52
      Top = 56
      Width = 38
      Height = 19
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Steps'
    end
    object Label38: TLabel
      Left = 40
      Top = 132
      Width = 52
      Height = 19
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Friction'
    end
    object Label39: TLabel
      Left = 16
      Top = 172
      Width = 76
      Height = 19
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Max radius'
    end
    object Label5: TLabel
      Left = 55
      Top = 25
      Width = 36
      Height = 19
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'dt = '
    end
    object Edit13: TEdit
      Left = 102
      Top = 87
      Width = 75
      Height = 27
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 0
      Text = '0.08'
    end
    object Button23: TButton
      Left = 17
      Top = 205
      Width = 101
      Height = 38
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Do repulsion'
      TabOrder = 1
      OnClick = Button23Click
    end
    object Edit25: TEdit
      Left = 102
      Top = 51
      Width = 75
      Height = 27
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 2
      Text = '500'
    end
    object Edit28: TEdit
      Left = 102
      Top = 128
      Width = 75
      Height = 27
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 3
      Text = '30'
    end
    object Edit29: TEdit
      Left = 102
      Top = 170
      Width = 75
      Height = 27
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 4
      Text = '50'
    end
    object CheckBox5: TCheckBox
      Left = 19
      Top = 274
      Width = 131
      Height = 24
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'record'
      TabOrder = 5
    end
    object Button31: TButton
      Left = 125
      Top = 205
      Width = 57
      Height = 38
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Halt'
      TabOrder = 6
      OnClick = Button31Click
    end
    object Edit12: TEdit
      Left = 103
      Top = 20
      Width = 75
      Height = 27
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 7
      Text = '0.2'
    end
  end
  object GroupBox5: TGroupBox
    Left = 9
    Top = 16
    Width = 252
    Height = 367
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Simulation control'
    Color = clGold
    ParentBackground = False
    ParentColor = False
    TabOrder = 16
    object Label1: TLabel
      Left = 12
      Top = 155
      Width = 43
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Time:'
    end
    object Label3: TLabel
      Left = 10
      Top = 220
      Width = 96
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Duration, ms'
    end
    object Label27: TLabel
      Left = 5
      Top = 252
      Width = 99
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'TimeTick, ms'
    end
    object Label6: TLabel
      Left = 14
      Top = 177
      Width = 110
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Compute time:'
    end
    object Button6: TButton
      Left = 7
      Top = 28
      Width = 118
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Create model'
      TabOrder = 0
      OnClick = Button6Click
    end
    object Button1: TButton
      Left = 134
      Top = 28
      Width = 86
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Run'
      Enabled = False
      TabOrder = 1
      OnClick = Button1Click
    end
    object Button11: TButton
      Left = 7
      Top = 70
      Width = 118
      Height = 36
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Stop'
      Enabled = False
      TabOrder = 2
      OnClick = Button11Click
    end
    object Button10: TButton
      Left = 121
      Top = 317
      Width = 103
      Height = 36
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Exit program'
      TabOrder = 3
      OnClick = Button10Click
    end
    object Edit2: TEdit
      Left = 108
      Top = 214
      Width = 112
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 4
      Text = '16000'
    end
    object Edit22: TEdit
      Left = 108
      Top = 247
      Width = 112
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 5
      Text = '0.0075'
    end
    object Button18: TButton
      Left = 7
      Top = 279
      Width = 217
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Simulation Parameters'
      TabOrder = 6
      OnClick = Button18Click
    end
    object Button27: TButton
      Left = 134
      Top = 70
      Width = 86
      Height = 36
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Continue'
      Enabled = False
      TabOrder = 7
      OnClick = Button27Click
    end
    object Button32: TButton
      Left = 77
      Top = 118
      Width = 86
      Height = 36
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Re-Run'
      Enabled = False
      TabOrder = 8
      OnClick = Button32Click
    end
    object Button33: TButton
      Left = 7
      Top = 118
      Width = 67
      Height = 36
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Halt'
      Enabled = False
      TabOrder = 9
      OnClick = Button33Click
    end
    object Button5: TButton
      Left = 64
      Top = 317
      Width = 56
      Height = 38
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Tests'
      TabOrder = 10
      OnClick = Button5Click
    end
    object Button4: TButton
      Left = 7
      Top = 317
      Width = 58
      Height = 38
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Loops'
      TabOrder = 11
      OnClick = Button4Click
    end
  end
  object GroupBox6: TGroupBox
    Left = 5
    Top = 391
    Width = 256
    Height = 319
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Output'
    Color = clPink
    ParentBackground = False
    ParentColor = False
    TabOrder = 17
    object Label2: TLabel
      Left = 11
      Top = 71
      Width = 127
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Output sampl,ms'
    end
    object Label12: TLabel
      Left = 13
      Top = 253
      Width = 32
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 't1 ='
    end
    object Label13: TLabel
      Left = 13
      Top = 289
      Width = 32
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 't2 ='
    end
    object Edit1: TEdit
      Left = 153
      Top = 67
      Width = 86
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 0
      Text = '0.75'
    end
    object CheckBox2: TCheckBox
      Left = 8
      Top = 136
      Width = 145
      Height = 26
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Monitor Ca'
      TabOrder = 1
    end
    object Edit10: TEdit
      Left = 52
      Top = 250
      Width = 113
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 2
      Text = '15000'
    end
    object Edit11: TEdit
      Left = 52
      Top = 279
      Width = 113
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 3
      Text = '16000'
    end
    object CheckBox4: TCheckBox
      Left = 8
      Top = 212
      Width = 200
      Height = 27
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Write images in [t1, t2]'
      TabOrder = 4
    end
    object CheckBox12: TCheckBox
      Left = 8
      Top = 101
      Width = 200
      Height = 25
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Output each TimeTick'
      TabOrder = 5
    end
    object CheckBox6: TCheckBox
      Left = 8
      Top = 175
      Width = 211
      Height = 24
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'finish-save-all-exit'
      TabOrder = 6
    end
    object Button2: TButton
      Left = 170
      Top = 20
      Width = 70
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Plots'
      TabOrder = 7
      OnClick = Button2Click
    end
    object Button3: TButton
      Left = 7
      Top = 20
      Width = 66
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Images'
      TabOrder = 8
      OnClick = Button3Click
    end
    object Button16: TButton
      Left = 77
      Top = 20
      Width = 92
      Height = 37
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Img Control'
      TabOrder = 9
      OnClick = Button16Click
    end
    object Button28: TButton
      Left = 129
      Top = 133
      Width = 99
      Height = 36
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'save report'
      TabOrder = 10
      OnClick = Button28Click
    end
  end
  object Button34: TButton
    Left = 4
    Top = 1114
    Width = 75
    Height = 36
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Create'
    TabOrder = 18
    OnClick = Button34Click
  end
  object Edit5: TEdit
    Left = 176
    Top = 1188
    Width = 1355
    Height = 29
    Margins.Left = 7
    Margins.Top = 7
    Margins.Right = 7
    Margins.Bottom = 7
    TabOrder = 19
  end
  object GroupBox2: TGroupBox
    Left = 583
    Top = 1040
    Width = 216
    Height = 104
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'AP analysis'
    Color = clMoneyGreen
    ParentBackground = False
    ParentColor = False
    TabOrder = 20
    object Label44: TLabel
      Left = 27
      Top = 71
      Width = 47
      Height = 21
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'for T>'
    end
    object Button26: TButton
      Left = 9
      Top = 30
      Width = 83
      Height = 39
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Find CL'
      TabOrder = 0
      OnClick = Button26Click
    end
    object Button17: TButton
      Left = 97
      Top = 32
      Width = 110
      Height = 36
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      Caption = 'Save CL.txt'
      TabOrder = 1
      OnClick = Button17Click
    end
    object Edit32: TEdit
      Left = 97
      Top = 71
      Width = 110
      Height = 29
      Margins.Left = 7
      Margins.Top = 7
      Margins.Right = 7
      Margins.Bottom = 7
      TabOrder = 2
      Text = '6000'
    end
  end
  object Memo1: TMemo
    Left = 1103
    Top = 129
    Width = 191
    Height = 541
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Lines.Strings = (
      '0'#9'0'
      '1'#9'0'
      '2'#9'0'
      '3'#9'50'
      '4'#9'48'
      '5'#9'39'
      '6'#9'136'
      '7'#9'92'
      '8'#9'70'
      '9'#9'81'
      '10'#9'51'
      '11'#9'44'
      '12'#9'40'
      '13'#9'31'
      '14'#9'28'
      '15'#9'29'
      '16'#9'32'
      '17'#9'24'
      '18'#9'21'
      '19'#9'23'
      '20'#9'18'
      '21'#9'13'
      '22'#9'13'
      '23'#9'5'
      '24'#9'9'
      '25'#9'6'
      '26'#9'7'
      '27'#9'5'
      '28'#9'5'
      '29'#9'5'
      '30'#9'5'
      '31'#9'5'
      '32'#9'1'
      '33'#9'8'
      '34'#9'10'
      '35'#9'3'
      '36'#9'2'
      '37'#9'2'
      '38'#9'4'
      '39'#9'5'
      '40'#9'2'
      '41'#9'2'
      '42'#9'3'
      '43'#9'2'
      '44'#9'3'
      '45'#9'2'
      '46'#9'4'
      '47'#9'1'
      '48'#9'1'
      '49'#9'3'
      '50'#9'3'
      '51'#9'0'
      '52'#9'1'
      '53'#9'3'
      '54'#9'2'
      '55'#9'1'
      '56'#9'0'
      '57'#9'2'
      '58'#9'2'
      '59'#9'0'
      '60'#9'0'
      '61'#9'2'
      '62'#9'2'
      '63'#9'1'
      '64'#9'2'
      '65'#9'1'
      '66'#9'0'
      '67'#9'1'
      '68'#9'1'
      '69'#9'0'
      '70'#9'2'
      '71'#9'2'
      '72'#9'1'
      '73'#9'1'
      '74'#9'1'
      '75'#9'2'
      '76'#9'1'
      '77'#9'0'
      '78'#9'0'
      '79'#9'1'
      '80'#9'0'
      '81'#9'1'
      '82'#9'0'
      '83'#9'0'
      '84'#9'0'
      '85'#9'0'
      '86'#9'1'
      '87'#9'0'
      '88'#9'1'
      '89'#9'1'
      '90'#9'0'
      '91'#9'0'
      '92'#9'1'
      '93'#9'0'
      '94'#9'1'
      '95'#9'0'
      '96'#9'0'
      '97'#9'1'
      '98'#9'0'
      '99'#9'1'
      '100'#9'0'
      '101'#9'0'
      '102'#9'0'
      '103'#9'1'
      '104'#9'0'
      '105'#9'0'
      '106'#9'0'
      '107'#9'0'
      '108'#9'0'
      '109'#9'0'
      '110'#9'0'
      '111'#9'0'
      '112'#9'0'
      '113'#9'0'
      '114'#9'0'
      '115'#9'0'
      '116'#9'0'
      '117'#9'0'
      '118'#9'0'
      '119'#9'0'
      '120'#9'0'
      '121'#9'2'
      '122'#9'0'
      '123'#9'0'
      '124'#9'0'
      '125'#9'0'
      '126'#9'0'
      '127'#9'0'
      '128'#9'1'
      '129'#9'1'
      '130'#9'0'
      '131'#9'0'
      '132'#9'0'
      '133'#9'0'
      '134'#9'0'
      '135'#9'0'
      '136'#9'0'
      '137'#9'0'
      '138'#9'0'
      '139'#9'0'
      '140'#9'0'
      '141'#9'0'
      '142'#9'0'
      '143'#9'0'
      '144'#9'0'
      '145'#9'0'
      '146'#9'0'
      '147'#9'0'
      '148'#9'0'
      '149'#9'0'
      '150'#9'0'
      '151'#9'0'
      '152'#9'0'
      '153'#9'0'
      '154'#9'0'
      '155'#9'0'
      '156'#9'0'
      '157'#9'0'
      '158'#9'0'
      '159'#9'0'
      '160'#9'0'
      '161'#9'0'
      '162'#9'0'
      '163'#9'0'
      '164'#9'0'
      '165'#9'0'
      '166'#9'0'
      '167'#9'0'
      '168'#9'0'
      '169'#9'0'
      '170'#9'0'
      '171'#9'0'
      '172'#9'0'
      '173'#9'0'
      '174'#9'0'
      '175'#9'0'
      '176'#9'0'
      '177'#9'0'
      '178'#9'0'
      '179'#9'0'
      '180'#9'0'
      '181'#9'0'
      '182'#9'0'
      '183'#9'0'
      '184'#9'0'
      '185'#9'1')
    ScrollBars = ssVertical
    TabOrder = 21
  end
  object Memo3: TMemo
    Left = 1302
    Top = 129
    Width = 229
    Height = 541
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    ScrollBars = ssVertical
    TabOrder = 22
  end
  object Edit3: TEdit
    Left = 1323
    Top = 675
    Width = 128
    Height = 29
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 23
    Text = '314.2'
  end
  object Edit6: TEdit
    Left = 684
    Top = 596
    Width = 67
    Height = 29
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 24
    Text = '1'
  end
  object Button12: TButton
    Left = 580
    Top = 551
    Width = 195
    Height = 35
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Histo RyR cluster sizes'
    TabOrder = 25
    OnClick = Button12Click
  end
  object RadioGroup2: TRadioGroup
    Left = 785
    Top = 545
    Width = 96
    Height = 94
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Source'
    ItemIndex = 1
    Items.Strings = (
      'Data'
      'Model')
    TabOrder = 26
  end
  object GroupBox4: TGroupBox
    Left = 1093
    Top = 742
    Width = 438
    Height = 400
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'CRU firing statistics'
    Color = clYellow
    ParentBackground = False
    ParentColor = False
    TabOrder = 27
    object Label14: TLabel
      Left = 314
      Top = 85
      Width = 19
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'To'
    end
    object Label15: TLabel
      Left = 136
      Top = 82
      Width = 79
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'CRU range'
    end
    object Label18: TLabel
      Left = 144
      Top = 117
      Width = 76
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Vm Range'
    end
    object Label19: TLabel
      Left = 314
      Top = 117
      Width = 19
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'To'
    end
    object Label20: TLabel
      Left = 169
      Top = 151
      Width = 51
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'For T>'
    end
    object Label24: TLabel
      Left = 12
      Top = 215
      Width = 173
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Big neighbor size range'
    end
    object Label26: TLabel
      Left = 94
      Top = 250
      Width = 19
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'To'
    end
    object Label29: TLabel
      Left = 243
      Top = 212
      Width = 133
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'neighborhood, um'
    end
    object Label30: TLabel
      Left = 4
      Top = 350
      Width = 38
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Total'
    end
    object Label37: TLabel
      Left = 159
      Top = 350
      Width = 38
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'close'
    end
    object Label49: TLabel
      Left = 309
      Top = 350
      Width = 17
      Height = 21
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = '%'
    end
    object Button14: TButton
      Left = 4
      Top = 72
      Width = 122
      Height = 34
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Make histo'
      TabOrder = 0
      OnClick = Button14Click
    end
    object Edit14: TEdit
      Left = 232
      Top = 78
      Width = 77
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 1
      Text = '3'
    end
    object Button19: TButton
      Left = 240
      Top = 37
      Width = 69
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'save all'
      TabOrder = 2
      OnClick = Button19Click
    end
    object Edit15: TEdit
      Left = 335
      Top = 78
      Width = 77
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 3
      Text = '6'
    end
    object Edit16: TEdit
      Left = 232
      Top = 116
      Width = 77
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 4
      Text = '-80'
    end
    object Edit17: TEdit
      Left = 335
      Top = 116
      Width = 77
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 5
      Text = '60'
    end
    object Button15: TButton
      Left = 4
      Top = 109
      Width = 122
      Height = 37
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'save this histo'
      TabOrder = 6
      OnClick = Button15Click
    end
    object Edit18: TEdit
      Left = 230
      Top = 147
      Width = 95
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 7
      Text = '6000'
    end
    object CheckBox9: TCheckBox
      Left = 5
      Top = 186
      Width = 396
      Height = 17
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'histo for CRUs with big neighbors'
      TabOrder = 8
    end
    object Edit19: TEdit
      Left = 14
      Top = 246
      Width = 77
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 9
      Text = '76'
    end
    object Edit20: TEdit
      Left = 117
      Top = 246
      Width = 77
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 10
      Text = 'max'
    end
    object Edit21: TEdit
      Left = 250
      Top = 240
      Width = 121
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 11
      Text = '1'
    end
    object Button20: TButton
      Left = 319
      Top = 36
      Width = 80
      Height = 32
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'load all'
      TabOrder = 12
      OnClick = Button20Click
    end
    object Button21: TButton
      Left = 12
      Top = 281
      Width = 91
      Height = 33
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'repaint'
      TabOrder = 13
      OnClick = Button21Click
    end
    object Button22: TButton
      Left = 113
      Top = 283
      Width = 284
      Height = 30
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'find CRUs with big neighbors'
      TabOrder = 14
      OnClick = Button22Click
    end
    object CheckBox10: TCheckBox
      Left = 24
      Top = 323
      Width = 301
      Height = 17
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'paint cluster with big neighbors'
      TabOrder = 15
    end
    object CheckBox8: TCheckBox
      Left = 24
      Top = 36
      Width = 169
      Height = 17
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'Collect statistics'
      Checked = True
      State = cbChecked
      TabOrder = 16
    end
    object Edit23: TEdit
      Left = 52
      Top = 347
      Width = 99
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 17
      Text = 'Edit23'
    end
    object Edit24: TEdit
      Left = 207
      Top = 347
      Width = 99
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 18
      Text = 'Edit24'
    end
    object Edit26: TEdit
      Left = 328
      Top = 347
      Width = 84
      Height = 29
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      TabOrder = 19
      Text = 'Edit25'
    end
  end
  object OpenDialog1: TOpenDialog
    Left = 881
    Top = 9
  end
end
