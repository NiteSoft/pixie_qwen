unit DatabaseSchemaDemo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls,
  Pixie.HtmlView, Pixie.Document, Pixie.Element;

type
  TForm1 = class(TForm)
    PixieHtmlView1: TPixieHtmlView;
    procedure FormCreate(Sender: TObject);
  private
    function GenerateDatabaseSchemaHTML: string;
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

// Генерация HTML для схемы базы данных
function TForm1.GenerateDatabaseSchemaHTML: string;
begin
  Result := 
    '<!DOCTYPE html>' +
    '<html>' +
    '<head>' +
    '  <style>' +
    '    body { font-family: Arial, sans-serif; background: #f5f5f5; padding: 20px; }' +
    '    .schema-container { display: flex; gap: 40px; justify-content: center; }' +
    '    .table { background: white; border: 2px solid #333; border-radius: 8px; overflow: hidden; min-width: 200px; }' +
    '    .table-header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 10px 15px; font-weight: bold; font-size: 14px; }' +
    '    .table-row { display: flex; border-bottom: 1px solid #e0e0e0; }' +
    '    .table-row:last-child { border-bottom: none; }' +
    '    .column-name { flex: 1; padding: 8px 12px; font-size: 13px; }' +
    '    .column-type { padding: 8px 12px; font-size: 12px; color: #666; background: #f9f9f9; border-left: 1px solid #e0e0e0; }' +
    '    .pk { background: #fff3cd; }' +
    '    .fk { background: #d1ecf1; }' +
    '    .key-badge { display: inline-block; padding: 2px 6px; border-radius: 3px; font-size: 10px; margin-left: 5px; }' +
    '    .pk-badge { background: #ffc107; color: #000; }' +
    '    .fk-badge { background: #17a2b8; color: #fff; }' +
    '    .relationship { position: absolute; height: 2px; background: #999; transform-origin: left center; }' +
    '    .relationship-label { position: absolute; background: white; padding: 2px 8px; font-size: 11px; color: #666; border: 1px solid #ddd; border-radius: 3px; }' +
    '  </style>' +
    '</head>' +
    '<body>' +
    '  <h2 style="text-align: center; color: #333;">Схема базы данных</h2>' +
    '  <div class="schema-container">' +
    
    // Таблица Users
    '    <div class="table">' +
    '      <div class="table-header">👤 Users</div>' +
    '      <div class="table-row"><div class="column-name pk">id<span class="key-badge pk-badge">PK</span></div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name">username</div><div class="column-type">VARCHAR(50)</div></div>' +
    '      <div class="table-row"><div class="column-name">email</div><div class="column-type">VARCHAR(100)</div></div>' +
    '      <div class="table-row"><div class="column-name">created_at</div><div class="column-type">TIMESTAMP</div></div>' +
    '    </div>' +
    
    // Таблица Orders
    '    <div class="table">' +
    '      <div class="table-header">📦 Orders</div>' +
    '      <div class="table-row"><div class="column-name pk">id<span class="key-badge pk-badge">PK</span></div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name fk">user_id<span class="key-badge fk-badge">FK</span></div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name">order_date</div><div class="column-type">DATE</div></div>' +
    '      <div class="table-row"><div class="column-name">total_amount</div><div class="column-type">DECIMAL(10,2)</div></div>' +
    '      <div class="table-row"><div class="column-name">status</div><div class="column-type">VARCHAR(20)</div></div>' +
    '    </div>' +
    
    // Таблица Products
    '    <div class="table">' +
    '      <div class="table-header">🛍️ Products</div>' +
    '      <div class="table-row"><div class="column-name pk">id<span class="key-badge pk-badge">PK</span></div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name">name</div><div class="column-type">VARCHAR(100)</div></div>' +
    '      <div class="table-row"><div class="column-name">price</div><div class="column-type">DECIMAL(10,2)</div></div>' +
    '      <div class="table-row"><div class="column-name">stock</div><div class="column-type">INT</div></div>' +
    '    </div>' +
    
    // Таблица Order_Items
    '    <div class="table">' +
    '      <div class="table-header">📋 Order Items</div>' +
    '      <div class="table-row"><div class="column-name pk">id<span class="key-badge pk-badge">PK</span></div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name fk">order_id<span class="key-badge fk-badge">FK</span></div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name fk">product_id<span class="key-badge fk-badge">FK</span></div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name">quantity</div><div class="column-type">INT</div></div>' +
    '      <div class="table-row"><div class="column-name">price</div><div class="column-type">DECIMAL(10,2)</div></div>' +
    '    </div>' +
    
    '  </div>' +
    
    // Легенда
    '  <div style="margin-top: 40px; padding: 15px; background: white; border-radius: 8px; max-width: 400px;">' +
    '    <h3 style="margin-top: 0;">Легенда:</h3>' +
    '    <div style="margin: 8px 0;"><span class="key-badge pk-badge">PK</span> — Первичный ключ</div>' +
    '    <div style="margin: 8px 0;"><span class="key-badge fk-badge">FK</span> — Внешний ключ</div>' +
    '  </div>' +
    
    '  <!-- SVG для рисования связей между таблицами -->' +
    '  <svg style="position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none;">' +
    '    <line x1="250" y1="200" x2="450" y2="200" stroke="#999" stroke-width="2" marker-end="url(#arrow)" />' +
    '    <line x1="650" y1="200" x2="850" y2="200" stroke="#999" stroke-width="2" marker-end="url(#arrow)" />' +
    '    <defs>' +
    '      <marker id="arrow" markerWidth="10" markerHeight="10" refX="9" refY="3" orient="auto">' +
    '        <path d="M0,0 L0,6 L9,3 z" fill="#999" />' +
    '      </marker>' +
    '    </defs>' +
    '  </svg>' +
    
    '</body>' +
    '</html>';
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  Width := 900;
  Height := 700;
  
  PixieHtmlView1 := TPixieHtmlView.Create(Self);
  PixieHtmlView1.Parent := Self;
  PixieHtmlView1.Align := alClient;
  PixieHtmlView1.LoadFromString(GenerateDatabaseSchemaHTML);
end;

end.
