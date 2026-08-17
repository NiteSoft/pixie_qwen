unit DBSchemaForm;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, ComCtrls,
  Pixie.HtmlView.VCL, Pixie.Element, Pixie.Document;

type
  TFormDBSchema = class(TForm)
    Panel1: TPanel;
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    PixieHtmlView: TPixieHtmlView;
    FDraggingTable: TPixieElement;
    FDragOffsetX, FDragOffsetY: TPixiePixel;
    
    function HandleElementClick(Sender: TObject; El: TObject): Boolean;
    procedure HandleMouseDown(IsLeft, IsDouble: Boolean; X, Y: Integer);
    procedure HandleMouseMove(X, Y: Integer);
    procedure HandleMouseUp(IsLeft: Boolean; X, Y: Integer);
    function GetTableElementAt(X, Y: Integer): TPixieElement;
    procedure UpdateTablePosition(TableEl: TPixieElement; NewLeft, NewTop: TPixiePixel);
    procedure GenerateDatabaseSchemaHTML;
  public
  end;

var
  FormDBSchema: TFormDBSchema;

implementation

{$R *.dfm}

procedure TFormDBSchema.FormCreate(Sender: TObject);
begin
  Caption := 'Схема базы данных - перетаскивание таблиц';
  Width := 1200;
  Height := 800;
  
  Panel1 := TPanel.Create(Self);
  Panel1.Parent := Self;
  Panel1.Align := alClient;
  Panel1.Color := clWhite;
  
  Label1 := TLabel.Create(Self);
  Label1.Parent := Panel1;
  Label1.Align := alBottom;
  Label1.Height := 30;
  Label1.Caption := 'Перетаскивайте таблицы мышкой за заголовок';
  Label1.Layout := tlCenter;
  Label1.Font.Size := 12;
  
  // Создаем TPixieHtmlView программно
  PixieHtmlView := TPixieHtmlView.Create(Self);
  PixieHtmlView.Parent := Panel1;
  PixieHtmlView.Align := alClient;
  PixieHtmlView.Color := clWhite;
  PixieHtmlView.OnElementClick := HandleElementClick;
  
  FDraggingTable := nil;
  
  // Генерируем и отображаем схему БД
  GenerateDatabaseSchemaHTML;
end;

procedure TFormDBSchema.FormDestroy(Sender: TObject);
begin
  // PixieHtmlView освобождается автоматически как дочерний компонент
end;

function TFormDBSchema.HandleElementClick(Sender: TObject; El: TObject): Boolean;
var
  TableEl: TPixieElement;
begin
  // Обработка клика на таблицу
  TableEl := TPixieElement(El);
  if (TableEl <> nil) and (TableEl.ClassName = 'TPixieElDiv') then
  begin
    // Проверяем, что это таблица (имеет data-table атрибут)
    if TableEl.GetAttribute('data-table') <> '' then
    begin
      Label1.Caption := 'Выбрана таблица: ' + TableEl.GetAttribute('data-table');
      Result := True;
      Exit;
    end;
  end;
  Result := False;
end;

procedure TFormDBSchema.HandleMouseDown(IsLeft, IsDouble: Boolean; X, Y: Integer);
var
  TableEl: TPixieElement;
  HeaderEl: TPixieElement;
  Rect: TPixiePosition;
begin
  if not IsLeft or (PixieHtmlView.Document = nil) then Exit;
  
  // Находим элемент под курсором
  TableEl := GetTableElementAt(X, Y);
  if TableEl = nil then Exit;
  
  // Проверяем, что кликнули на заголовок таблицы
  HeaderEl := TableEl.GetFirstChild;
  while (HeaderEl <> nil) do
  begin
    if HeaderEl.GetAttribute('class') = 'table-header' then
    begin
      // Вычисляем смещение курсора относительно левого верхнего угла таблицы
      Rect := HeaderEl.GetContentRect;
      FDragOffsetX := X - Rect.Left;
      FDragOffsetY := Y - Rect.Top;
      FDraggingTable := TableEl;
      Label1.Caption := 'Перетаскивание: ' + TableEl.GetAttribute('data-table');
      Break;
    end;
    HeaderEl := HeaderEl.GetNextSibling;
  end;
end;

procedure TFormDBSchema.HandleMouseMove(X, Y: Integer);
begin
  if FDraggingTable <> nil then
  begin
    // Обновляем позицию таблицы
    UpdateTablePosition(FDraggingTable, X - FDragOffsetX, Y - FDragOffsetY);
  end;
end;

procedure TFormDBSchema.HandleMouseUp(IsLeft: Boolean; X, Y: Integer);
begin
  if FDraggingTable <> nil then
  begin
    Label1.Caption := 'Таблица "' + FDraggingTable.GetAttribute('data-table') + '" перемещена';
    FDraggingTable := nil;
    PixieHtmlView.Invalidate;
  end;
end;

function TFormDBSchema.GetTableElementAt(X, Y: Integer): TPixieElement;
var
  RootRender: Pointer;
begin
  Result := nil;
  if PixieHtmlView.Document = nil then Exit;
  
  // Получаем корневой RenderItem и используем GetElementByPoint
  RootRender := PixieHtmlView.Document.GetRootRender;
  if RootRender = nil then Exit;
  
  // Ищем элемент под курсором через RenderItem
  Result := TPixieRenderItem(RootRender).GetElementByPoint(X, Y, X, Y, nil);
  if Result = nil then Exit;
  
  // Поднимаемся к родительскому элементу таблицы
  while (Result <> nil) and (Result.GetAttribute('data-table') = '') do
  begin
    Result := Result.GetParent;
  end;
end;

procedure TFormDBSchema.UpdateTablePosition(TableEl: TPixieElement; NewLeft, NewTop: TPixiePixel);
var
  Style: string;
begin
  if TableEl = nil then Exit;
  
  // Обновляем style атрибут с новыми координатами
  Style := Format('left: %.0fpx; top: %.0fpx;', [NewLeft, NewTop]);
  TableEl.SetAttribute('style', Style);
  
  // Перерисовываем документ
  PixieHtmlView.Document.Rebuild;
end;

procedure TFormDBSchema.GenerateDatabaseSchemaHTML;
var
  HTML: string;
begin
  // Формируем HTML с таблицами базы данных и SVG связями
  // Важно: у каждой таблицы есть id и data-table атрибуты для поиска в коде Delphi
  HTML := 
    '<!DOCTYPE html>' +
    '<html>' +
    '<head>' +
    '  <style>' +
    '    body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background: #f5f5f5; }' +
    '    .schema-container { position: relative; width: 100%; height: 700px; }' +
    '    .table-box {' +
    '      position: absolute;' +
    '      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);' +
    '      border-radius: 8px;' +
    '      box-shadow: 0 4px 6px rgba(0,0,0,0.3);' +
    '      color: white;' +
    '      padding: 0;' +
    '      min-width: 200px;' +
    '      user-select: none;' +
    '    }' +
    '    .table-header {' +
    '      background: rgba(0,0,0,0.2);' +
    '      padding: 10px;' +
    '      font-weight: bold;' +
    '      border-radius: 8px 8px 0 0;' +
    '      cursor: move;' +
    '    }' +
    '    .table-columns { padding: 10px; }' +
    '    .column { padding: 4px 0; border-bottom: 1px solid rgba(255,255,255,0.2); }' +
    '    .column:last-child { border-bottom: none; }' +
    '    .pk { color: #ffd700; font-weight: bold; }' +
    '    .fk { color: #90ee90; }' +
    '    svg { position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; }' +
    '    .connection-line { stroke: #666; stroke-width: 2; fill: none; }' +
    '    .connection-arrow { fill: #666; }' +
    '  </style>' +
    '</head>' +
    '<body>' +
    '  <div class="schema-container" id="schema">' +
    '    <!-- SVG для связей между таблицами -->' +
    '    <svg id="connections">' +
    '      <!-- Связь Users -> Orders -->' +
    '      <line class="connection-line" x1="250" y1="150" x2="550" y2="100" />' +
    '      <polygon class="connection-arrow" points="550,100 540,95 540,105" />' +
    '      <!-- Связь Orders -> OrderItems -->' +
    '      <line class="connection-line" x1="650" y1="150" x2="900" y2="200" />' +
    '      <polygon class="connection-arrow" points="900,200 890,195 890,205" />' +
    '      <!-- Связь Products -> OrderItems -->' +
    '      <line class="connection-line" x1="950" y1="350" x2="900" y2="250" />' +
    '      <polygon class="connection-arrow" points="900,250 895,260 905,260" />' +
    '    </svg>' +
    '    ' +
    '    <!-- Таблица Users -->' +
    '    <div id="table-users" class="table-box" data-table="Users" style="left: 50px; top: 50px;">' +
    '      <div class="table-header">📊 Users</div>' +
    '      <div class="table-columns">' +
    '        <div class="column pk">🔑 id: INT (PK)</div>' +
    '        <div class="column">username: VARCHAR(50)</div>' +
    '        <div class="column">email: VARCHAR(100)</div>' +
    '        <div class="column">created_at: TIMESTAMP</div>' +
    '      </div>' +
    '    </div>' +
    '    ' +
    '    <!-- Таблица Orders -->' +
    '    <div id="table-orders" class="table-box" data-table="Orders" style="left: 500px; top: 50px;">' +
    '      <div class="table-header">📋 Orders</div>' +
    '      <div class="table-columns">' +
    '        <div class="column pk">🔑 id: INT (PK)</div>' +
    '        <div class="column fk">🔗 user_id: INT (FK)</div>' +
    '        <div class="column">order_date: DATE</div>' +
    '        <div class="column">total_amount: DECIMAL</div>' +
    '      </div>' +
    '    </div>' +
    '    ' +
    '    <!-- Таблица OrderItems -->' +
    '    <div id="table-orderitems" class="table-box" data-table="OrderItems" style="left: 850px; top: 200px;">' +
    '      <div class="table-header">📝 OrderItems</div>' +
    '      <div class="table-columns">' +
    '        <div class="column pk">🔑 id: INT (PK)</div>' +
    '        <div class="column fk">🔗 order_id: INT (FK)</div>' +
    '        <div class="column fk">🔗 product_id: INT (FK)</div>' +
    '        <div class="column">quantity: INT</div>' +
    '        <div class="column">price: DECIMAL</div>' +
    '      </div>' +
    '    </div>' +
    '    ' +
    '    <!-- Таблица Products -->' +
    '    <div id="table-products" class="table-box" data-table="Products" style="left: 850px; top: 400px;">' +
    '      <div class="table-header">📦 Products</div>' +
    '      <div class="table-columns">' +
    '        <div class="column pk">🔑 id: INT (PK)</div>' +
    '        <div class="column">name: VARCHAR(100)</div>' +
    '        <div class="column">description: TEXT</div>' +
    '        <div class="column">price: DECIMAL</div>' +
    '      </div>' +
    '    </div>' +
    '  </div>' +
    '</body>' +
    '</html>';
  
  // Загрузка HTML в компонент TPixieHtmlView
  PixieHtmlView.LoadFromString(HTML, '');
end;

end.
