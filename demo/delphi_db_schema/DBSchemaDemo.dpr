program DBSchemaDemo;

uses
  Vcl.Forms,
  DBSchemaForm in 'DBSchemaForm.pas' {FormDBSchema};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormDBSchema, FormDBSchema);
  Application.Run;
end.
