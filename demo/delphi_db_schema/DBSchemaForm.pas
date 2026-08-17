unit DBSchemaForm;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, ComCtrls;

type
  TFormDBSchema = class(TForm)
    Panel1: TPanel;
    PixieHtmlView: TPanel; // Замените на ваш TPixieHtmlView при подключении
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure PixieHtmlViewMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PixieHtmlViewMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure PixieHtmlViewMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    FDragging: Boolean;
    FDragStartX, FDragStartY: Integer;
    FOriginalLeft, FOriginalTop: Integer;
    procedure GenerateDatabaseSchemaHTML;
  public
  end;

var
  FormDBSchema: TFormDBSchema;

implementation

{$R *.dfm}

procedure TFormDBSchema.FormCreate(Sender: TObject);
begin
  // Настройка панели для отображения HTML (замените на TPixieHtmlView)
  PixieHtmlView.Align := alClient;
  PixieHtmlView.Color := clWhite;
  PixieHtmlView.ParentColor := False;
  
  // Включаем перетаскивание
  PixieHtmlView.Cursor := crHandPoint;
  
  FDragging := False;
  
  // Генерируем и отображаем схему БД
  GenerateDatabaseSchemaHTML;
end;

procedure TFormDBSchema.GenerateDatabaseSchemaHTML;
var
  HTML: string;
  Stream: TStringStream;
begin
  // Формируем HTML с таблицами базы данных и SVG связями
  HTML := 
    '<!DOCTYPE html>' +
    '<html>' +
    '<head>' +
    '  <style>' +
    '    body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background: #f5f5f5; }' +
    '    .schema-container { position: relative; width: 100%; height: 600px; }' +
    '    .table-box {' +
    '      position: absolute;' +
    '      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);' +
    '      border-radius: 8px;' +
    '      box-shadow: 0 4px 6px rgba(0,0,0,0.3);' +
    '      color: white;' +
    '      padding: 0;' +
    '      min-width: 200px;' +
    '      user-select: none;' +
    '      cursor: move;' +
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
    '    <div class="table-box" style="left: 50px; top: 50px;" data-table="Users">' +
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
    '    <div class="table-box" style="left: 500px; top: 50px;" data-table="Orders">' +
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
    '    <div class="table-box" style="left: 850px; top: 200px;" data-table="OrderItems">' +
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
    '    <div class="table-box" style="left: 850px; top: 400px;" data-table="Products">' +
    '      <div class="table-header">📦 Products</div>' +
    '      <div class="table-columns">' +
    '        <div class="column pk">🔑 id: INT (PK)</div>' +
    '        <div class="column">name: VARCHAR(100)</div>' +
    '        <div class="column">description: TEXT</div>' +
    '        <div class="column">price: DECIMAL</div>' +
    '      </div>' +
    '    </div>' +
    '  </div>' +
    '  ' +
    '  <script>' +
    '    // JavaScript для перетаскивания таблиц внутри HTML' +
    '    const tables = document.querySelectorAll(".table-box");' +
    '    let draggedElement = null;' +
    '    let offsetX, offsetY;' +
    '    ' +
    '    tables.forEach(table => {' +
    '      table.addEventListener("mousedown", function(e) {' +
    '        draggedElement = this;' +
    '        offsetX = e.clientX - this.getBoundingClientRect().left;' +
    '        offsetY = e.clientY - this.getBoundingClientRect().top;' +
    '        this.style.zIndex = 1000;' +
    '        this.style.opacity = 0.9;' +
    '      });' +
    '    });' +
    '    ' +
    '    document.addEventListener("mousemove", function(e) {' +
    '      if (draggedElement) {' +
    '        const container = document.getElementById("schema");' +
    '        const rect = container.getBoundingClientRect();' +
    '        let newLeft = e.clientX - rect.left - offsetX;' +
    '        let newTop = e.clientY - rect.top - offsetY;' +
    '        ' +
    '        // Ограничиваем перемещение пределами контейнера' +
    '        newLeft = Math.max(0, Math.min(newLeft, rect.width - draggedElement.offsetWidth));' +
    '        newTop = Math.max(0, Math.min(newTop, rect.height - draggedElement.offsetHeight));' +
    '        ' +
    '        draggedElement.style.left = newLeft + "px";' +
    '        draggedElement.style.top = newTop + "px";' +
    '        ' +
    '        // Здесь можно обновить SVG связи при перемещении' +
    '      }' +
    '    });' +
    '    ' +
    '    document.addEventListener("mouseup", function() {' +
    '      if (draggedElement) {' +
    '        draggedElement.style.zIndex = "";' +
    '        draggedElement.style.opacity = "";' +
    '        draggedElement = null;' +
    '        ' +
    '        // Перерисовать связи после перемещения' +
    '        updateConnections();' +
    '      }' +
    '    });' +
    '    ' +
    '    function updateConnections() {' +
    '      // Функция для обновления SVG линий при изменении позиций таблиц' +
    '      console.log("Связи обновлены");' +
    '    }' +
    '  </script>' +
    '</body>' +
    '</html>';
  
  // Загрузка HTML в компонент TPixieHtmlView
  Stream := TStringStream.Create(HTML, TEncoding.UTF8);
  try
    // PixieHtmlView.LoadFromStream(Stream); // Раскомментируйте при подключении TPixieHtmlView
    // Для демонстрации покажем, что HTML готов
    Label1.Caption := 'HTML сгенерирован! Длина: ' + IntToStr(Length(HTML)) + ' симв.';
  finally
    Stream.Free;
  end;
end;

procedure TFormDBSchema.PixieHtmlViewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FDragging := True;
    FDragStartX := X;
    FDragStartY := Y;
    FOriginalLeft := PixieHtmlView.Left;
    FOriginalTop := PixieHtmlView.Top;
    PixieHtmlView.Cursor := crSizeAll;
  end;
end;

procedure TFormDBSchema.PixieHtmlViewMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  if FDragging then
  begin
    PixieHtmlView.Left := FOriginalLeft + (X - FDragStartX);
    PixieHtmlView.Top := FOriginalTop + (Y - FDragStartY);
  end;
end;

procedure TFormDBSchema.PixieHtmlViewMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FDragging then
  begin
    FDragging := False;
    PixieHtmlView.Cursor := crHandPoint;
  end;
end;

end.
