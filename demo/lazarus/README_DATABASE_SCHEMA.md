# Отображение схемы базы данных с помощью Pixie

Этот пример демонстрирует, как использовать компонент **TPixieHtmlView** для отображения схемы базы данных с таблицами и связями.

## Основные возможности

Компонент `TPixieHtmlView` из библиотеки Pixie позволяет рендерить HTML/CSS контент, что даёт возможность создавать визуальные представления схем баз данных используя стандартные веб-технологии:

- **HTML5** для структуры
- **CSS3** для стилизации (Flexbox, Grid, градиенты)
- **SVG** для рисования связей между таблицами

## Пример использования

### 1. Базовый пример с готовым HTML

```pascal
procedure TForm1.FormCreate(Sender: TObject);
begin
  PixieHtmlView1.LoadFromString(GenerateDatabaseSchemaHTML);
end;

function TForm1.GenerateDatabaseSchemaHTML: string;
begin
  Result := 
    '<!DOCTYPE html>' +
    '<html>' +
    '<head>' +
    '  <style>' +
    '    .table { background: white; border: 2px solid #333; border-radius: 8px; }' +
    '    .table-header { background: linear-gradient(135deg, #667eea, #764ba2); color: white; padding: 10px; }' +
    '    .table-row { display: flex; border-bottom: 1px solid #e0e0e0; }' +
    '    .column-name { flex: 1; padding: 8px; }' +
    '    .column-type { padding: 8px; color: #666; }' +
    '    .pk { background: #fff3cd; }' +
    '    .fk { background: #d1ecf1; }' +
    '  </style>' +
    '</head>' +
    '<body>' +
    '  <div class="table">' +
    '    <div class="table-header">Users</div>' +
    '    <div class="table-row"><div class="column-name pk">id (PK)</div><div class="column-type">INT</div></div>' +
    '    <div class="table-row"><div class="column-name">username</div><div class="column-type">VARCHAR(50)</div></div>' +
    '  </div>' +
    '</body>' +
    '</html>';
end;
```

### 2. Динамическая генерация из метаданных БД

```pascal
function TForm1.BuildTableHTML(const TableName: string; Columns: TStrings): string;
var
  i: Integer;
  ColumnDef: string;
  Parts: TArray<string>;
  ColName, ColType: string;
begin
  Result := '<div class="table">' + sLineBreak;
  Result := Result + '  <div class="table-header">' + TableName + '</div>' + sLineBreak;
  
  for i := 0 to Columns.Count - 1 do
  begin
    ColumnDef := Columns[i];
    Parts := ColumnDef.Split([':']);
    ColName := Parts[0];
    ColType := Parts[1];
    
    // Определяем тип ключа
    if Pos('PK', ColName) > 0 then
      Result := Result + '  <div class="table-row"><div class="column-name pk">' + ColName + 
                ' <span class="key-badge pk-badge">PK</span></div>' +
                '<div class="column-type">' + ColType + '</div></div>' + sLineBreak
    else if Pos('FK', ColName) > 0 then
      Result := Result + '  <div class="table-row"><div class="column-name fk">' + ColName + 
                ' <span class="key-badge fk-badge">FK</span></div>' +
                '<div class="column-type">' + ColType + '</div></div>' + sLineBreak
    else
      Result := Result + '  <div class="table-row"><div class="column-name">' + ColName + 
                '</div><div class="column-type">' + ColType + '</div></div>' + sLineBreak;
  end;
  
  Result := Result + '</div>';
end;
```

### 3. Добавление SVG-связей между таблицами

```pascal
function TForm1.AddRelationshipsSVG: string;
begin
  Result := 
    '<svg style="position: absolute; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none;">' +
    '  <defs>' +
    '    <marker id="arrow" markerWidth="10" markerHeight="10" refX="9" refY="3" orient="auto">' +
    '      <path d="M0,0 L0,6 L9,3 z" fill="#999" />' +
    '    </marker>' +
    '  </defs>' +
    '  <!-- Связь Users -> Orders -->' +
    '  <line x1="250" y1="200" x2="450" y2="200" ' +
    '        stroke="#999" stroke-width="2" marker-end="url(#arrow)" />' +
    '  <!-- Связь Orders -> OrderItems -->' +
    '  <line x1="650" y1="200" x2="850" y2="200" ' +
    '        stroke="#999" stroke-width="2" marker-end="url(#arrow)" />' +
    '</svg>';
end;
```

### 4. Интерактивная схема с обработкой кликов

```pascal
procedure TForm1.PixieHtmlView1AnchorClick(Sender: TObject; El: TObject; const Url: string);
var
  Element: TPixieElement;
begin
  // Обработка клика по таблице
  if Url.StartsWith('table:') then
  begin
    ShowMessage('Таблица: ' + Copy(Url, 7, MaxInt));
    // Здесь можно открыть детальную информацию о таблице
  end;
end;

// В HTML добавьте ссылки на таблицы:
// <a href="table:Users" style="text-decoration: none; color: inherit;">
//   <div class="table-header">Users</div>
// </a>
```

## Полная структура проекта

Проект включает:
- `DatabaseSchemaDemo.lpr` - главный файл проекта
- `DatabaseSchemaDemo.pas` - код формы с примером
- `DatabaseSchemaDemo.lfm` - форма Lazarus

## Запуск

1. Откройте `DatabaseSchemaDemo.lpi` в Lazarus
2. Убедитесь, что пакет Pixie установлен
3. Скомпилируйте и запустите проект

## Стилизация

Используйте CSS для кастомизации:

- **Градиенты** для заголовков таблиц
- **Flexbox/Grid** для расположения таблиц
- **Псевдо-классы** `:hover` для интерактивности
- **Анимации** для плавных переходов

## Преимущества подхода

✅ **Кроссплатформенность** - работает на Windows, Linux, macOS  
✅ **Без внешних зависимостей** - только Pure Pascal  
✅ **Гибкая стилизация** - полный контроль через CSS  
✅ **Интерактивность** - обработка кликов, hover-эффекты  
✅ **Экспорт в PDF** - встроенная поддержка через TPixiePdfExport  

## См. также

- [Документация Pixie](https://gitlab.com/retrofoxed/pixie)
- Демо-проект в папке `/demo/lazarus/`
- Примеры Markdown и HTML рендеринга
