object fImage: TfImage
  Left = 2111
  Top = 181
  Margins.Left = 4
  Margins.Top = 4
  Margins.Right = 4
  Margins.Bottom = 4
  Caption = 'Image control unit'
  ClientHeight = 800
  ClientWidth = 701
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -17
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OnCreate = FormCreate
  PixelsPerInch = 144
  TextHeight = 20
  object Label9: TLabel
    Left = 334
    Top = 52
    Width = 115
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Casub Max (uM)'
  end
  object Label10: TLabel
    Left = 335
    Top = 82
    Width = 111
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Casub Min (uM)'
  end
  object Label8: TLabel
    Left = 311
    Top = 124
    Width = 106
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Pixels per voxel'
  end
  object Label1: TLabel
    Left = 172
    Top = 393
    Width = 85
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = '#Line scans'
  end
  object Label2: TLabel
    Left = 215
    Top = 429
    Width = 29
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'at X'
  end
  object Label3: TLabel
    Left = 215
    Top = 465
    Width = 29
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'at Y'
  end
  object Label18: TLabel
    Left = 50
    Top = 581
    Width = 69
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'File name'
  end
  object Label4: TLabel
    Left = 43
    Top = 618
    Width = 172
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Export rate [output ticks]'
  end
  object Label5: TLabel
    Left = 310
    Top = 155
    Width = 115
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'JSR_paint_pixel'
  end
  object Label6: TLabel
    Left = 585
    Top = 162
    Width = 55
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Kd (uM)'
  end
  object Label7: TLabel
    Left = 334
    Top = 16
    Width = 104
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'JSR Max (mM)'
  end
  object Label13: TLabel
    Left = 222
    Top = 278
    Width = 71
    Height = 20
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Text size='
  end
  object Label11: TLabel
    Left = 47
    Top = 682
    Width = 136
    Height = 20
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'No image export '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -17
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Edit7: TEdit
    Left = 232
    Top = 48
    Width = 92
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 0
    Text = '10'
  end
  object Edit8: TEdit
    Left = 232
    Top = 76
    Width = 92
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 1
    Text = '0.15'
  end
  object Edit6: TEdit
    Left = 241
    Top = 120
    Width = 63
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 2
    Text = '4'
  end
  object Button1: TButton
    Left = 392
    Top = 377
    Width = 143
    Height = 37
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Scan line form'
    TabOrder = 3
    OnClick = Button1Click
  end
  object Edit1: TEdit
    Left = 268
    Top = 385
    Width = 100
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 4
    Text = '300'
  end
  object Edit2: TEdit
    Left = 268
    Top = 421
    Width = 100
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 5
    Text = '0'
  end
  object Edit3: TEdit
    Left = 268
    Top = 457
    Width = 100
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 6
    Text = '0'
  end
  object RadioGroup1: TRadioGroup
    Left = 35
    Top = 385
    Width = 121
    Height = 80
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Scan along'
    ItemIndex = 1
    Items.Strings = (
      'X'
      'Y')
    TabOrder = 7
  end
  object Button2: TButton
    Left = 400
    Top = 422
    Width = 135
    Height = 37
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Begin scan line'
    TabOrder = 8
    OnClick = Button2Click
  end
  object Button19: TButton
    Left = 43
    Top = 644
    Width = 157
    Height = 38
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Begin Image export'
    TabOrder = 9
    OnClick = Button19Click
  end
  object Button20: TButton
    Left = 208
    Top = 644
    Width = 147
    Height = 38
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Stop Image export'
    TabOrder = 10
    OnClick = Button20Click
  end
  object Edit13: TEdit
    Left = 127
    Top = 578
    Width = 266
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 11
    Text = 'image'
  end
  object Button3: TButton
    Left = 247
    Top = 184
    Width = 57
    Height = 39
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Update'
    TabOrder = 12
    OnClick = Button3Click
  end
  object Edit4: TEdit
    Left = 230
    Top = 614
    Width = 86
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 13
    Text = '6'
  end
  object Edit5: TEdit
    Left = 241
    Top = 148
    Width = 63
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 14
    Text = '6'
  end
  object RadioGroup2: TRadioGroup
    Left = 21
    Top = 120
    Width = 192
    Height = 108
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Center jSR to release'
    ItemIndex = 1
    Items.Strings = (
      'None'
      '1pixel plus'
      '1pixel minus')
    TabOrder = 15
  end
  object CheckBox3: TCheckBox
    Left = 34
    Top = 278
    Width = 172
    Height = 25
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'show time and Vm'
    Checked = True
    State = cbChecked
    TabOrder = 16
    OnClick = CheckBox3Click
  end
  object Button7: TButton
    Left = 478
    Top = 193
    Width = 145
    Height = 37
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'show color sch'
    TabOrder = 17
    OnClick = Button7Click
  end
  object Button8: TButton
    Left = 478
    Top = 12
    Width = 145
    Height = 37
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Show Image'
    TabOrder = 18
    OnClick = Button8Click
  end
  object CheckBox4: TCheckBox
    Left = 487
    Top = 128
    Width = 145
    Height = 26
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Exp correction'
    TabOrder = 19
  end
  object Edit9: TEdit
    Left = 487
    Top = 157
    Width = 90
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 20
    Text = '10'
  end
  object Edit10: TEdit
    Left = 235
    Top = 12
    Width = 89
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 21
    Text = '0.3'
  end
  object CheckBox8: TCheckBox
    Left = 47
    Top = 473
    Width = 131
    Height = 27
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'at test X or Y'
    Checked = True
    State = cbChecked
    TabOrder = 22
  end
  object Button5: TButton
    Left = 478
    Top = 59
    Width = 145
    Height = 37
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Image Refresh'
    TabOrder = 23
    OnClick = Button5Click
  end
  object Edit14: TEdit
    Left = 310
    Top = 276
    Width = 90
    Height = 28
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 24
    Text = '12'
  end
  object CheckBox5: TCheckBox
    Left = 492
    Top = 240
    Width = 169
    Height = 17
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Use color scheme'
    TabOrder = 25
  end
  object CheckBox1: TCheckBox
    Left = 58
    Top = 732
    Width = 157
    Height = 17
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = 'Show Ca sensor'
    TabOrder = 26
  end
end
