object fLoop: TfLoop
  Left = 0
  Top = 0
  Margins.Left = 5
  Margins.Top = 5
  Margins.Right = 5
  Margins.Bottom = 5
  Caption = 'Loops'
  ClientHeight = 634
  ClientWidth = 972
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -18
  Font.Name = 'Segoe UI'
  Font.Style = []
  PixelsPerInch = 144
  TextHeight = 25
  object Label1: TLabel
    Left = 288
    Top = 134
    Width = 36
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Start'
  end
  object Label2: TLabel
    Left = 292
    Top = 181
    Width = 30
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'End'
  end
  object Label3: TLabel
    Left = 289
    Top = 223
    Width = 35
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Step'
  end
  object Label4: TLabel
    Left = 10
    Top = 10
    Width = 76
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Loop#???'
  end
  object Label9: TLabel
    Left = 22
    Top = 266
    Width = 78
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Subfolder'
  end
  object Label12: TLabel
    Left = 288
    Top = 10
    Width = 191
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = '% Progress current loop'
  end
  object Label13: TLabel
    Left = 10
    Top = 45
    Width = 153
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Curretl Loop Time='
  end
  object Label14: TLabel
    Left = 10
    Top = 80
    Width = 171
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Total Compute Time='
  end
  object Label15: TLabel
    Left = 349
    Top = 45
    Width = 130
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = '% Progress total'
  end
  object Label8: TLabel
    Left = 522
    Top = 97
    Width = 355
    Height = 25
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Result summary (parameter, mean CL, SD CL)'
  end
  object Button1: TButton
    Left = 96
    Top = 134
    Width = 133
    Height = 38
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Density Loop1 '
    TabOrder = 0
    OnClick = Button1Click
  end
  object Edit1: TEdit
    Left = 372
    Top = 134
    Width = 121
    Height = 33
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 1
    Text = '10'
  end
  object Edit2: TEdit
    Left = 372
    Top = 177
    Width = 121
    Height = 33
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 2
    Text = '200'
  end
  object Edit3: TEdit
    Left = 372
    Top = 220
    Width = 121
    Height = 33
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 3
    Text = '10'
  end
  object Edit7: TEdit
    Left = 102
    Top = 263
    Width = 391
    Height = 33
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 4
    Text = 'RyRdens'
  end
  object ProgressBar1: TProgressBar
    Left = 522
    Top = 10
    Width = 391
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Step = 1
    TabOrder = 5
  end
  object ProgressBar2: TProgressBar
    Left = 522
    Top = 46
    Width = 391
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Step = 1
    TabOrder = 6
  end
  object Memo1: TMemo
    Left = 503
    Top = 132
    Width = 434
    Height = 451
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    ScrollBars = ssVertical
    TabOrder = 7
  end
  object Button3: TButton
    Left = 636
    Top = 593
    Width = 169
    Height = 38
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'copy to clipboard '
    TabOrder = 8
    OnClick = Button3Click
  end
  object Button6: TButton
    Left = 274
    Top = 588
    Width = 91
    Height = 36
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'halt'
    TabOrder = 9
    OnClick = Button6Click
  end
  object Timer1: TTimer
    Interval = 0
    OnTimer = Timer1Timer
    Left = 24
    Top = 158
  end
end
