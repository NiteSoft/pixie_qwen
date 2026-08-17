object FormDBSchema: TFormDBSchema
  Left = 0
  Top = 0
  Caption = 'Схема базы данных - Delphi Demo'
  ClientHeight = 680
  ClientWidth = 1200
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 1200
    Height = 680
    Align = alClient
    BevelOuter = bvNone
    ParentBackground = False
    TabOrder = 0
    object PixieHtmlView: TPanel
      Left = 0
      Top = 0
      Width = 1200
      Height = 650
      Align = alClient
      BevelOuter = bvLowered
      Color = clWhite
      ParentBackground = False
      TabOrder = 0
      OnMouseDown = PixieHtmlViewMouseDown
      OnMouseMove = PixieHtmlViewMouseMove
      OnMouseUp = PixieHtmlViewMouseUp
    end
    object Label1: TLabel
      Left = 10
      Top = 655
      Width = 200
      Height = 13
      Caption = 'HTML готов к загрузке в TPixieHtmlView'
    end
  end
end
