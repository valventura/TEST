object fMeasure: TfMeasure
  Left = 8
  Top = 12
  Margins.Left = 5
  Margins.Top = 5
  Margins.Right = 5
  Margins.Bottom = 5
  BorderStyle = bsSizeToolWin
  Caption = 'Measuring and curve fit Module'
  ClientHeight = 270
  ClientWidth = 635
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -17
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  PixelsPerInch = 144
  TextHeight = 20
  object Memo1: TMemo
    Left = 0
    Top = -2
    Width = 650
    Height = 220
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    ScrollBars = ssBoth
    TabOrder = 0
  end
  object Button13: TButton
    Left = 3
    Top = 224
    Width = 164
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Save to c:\cursors.txt'
    TabOrder = 1
    OnClick = Button13Click
  end
  object CheckBox2: TCheckBox
    Left = 384
    Top = 225
    Width = 74
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'x2 - x1'
    Checked = True
    State = cbChecked
    TabOrder = 2
  end
  object Button17: TButton
    Left = 171
    Top = 224
    Width = 57
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Clear'
    TabOrder = 3
    OnClick = Button17Click
  end
  object Button14: TButton
    Left = 234
    Top = 224
    Width = 141
    Height = 30
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Copy to clipboard'
    TabOrder = 4
    OnClick = Button14Click
  end
  object CheckBox3: TCheckBox
    Left = 462
    Top = 225
    Width = 69
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'x1,x2'
    Checked = True
    State = cbChecked
    TabOrder = 5
  end
  object CheckBox4: TCheckBox
    Left = 536
    Top = 225
    Width = 70
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'y1-y3'
    Checked = True
    State = cbChecked
    TabOrder = 6
  end
  object CheckBox1: TCheckBox
    Left = 12
    Top = 264
    Width = 194
    Height = 26
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = '# points for fit curve ='
    TabOrder = 7
  end
  object Edit1: TEdit
    Left = 204
    Top = 260
    Width = 98
    Height = 28
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    TabOrder = 8
    Text = '200'
  end
end
