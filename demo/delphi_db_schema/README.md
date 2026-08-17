# Схема базы данных в Delphi с перетаскиванием

## Обзор

Этот проект демонстрирует создание интерактивной схемы базы данных с использованием HTML/CSS/SVG и компонента **TPixieHtmlView** для Delphi.

## Возможности

✅ **Отображение таблиц БД** - красивые карточки с полями, типами данных  
✅ **Первичные и внешние ключи** - цветовое выделение (PK - золотой, FK - зелёный)  
✅ **SVG-связи** - стрелки между таблицами показывают отношения  
✅ **Перетаскивание мышкой** - таблицы можно двигать внутри HTML (JavaScript)  
✅ **Перетаскивание всего вида** - панель с HTML можно двигать по форме (Delphi)  
✅ **Адаптивный дизайн** - градиенты, тени, Flexbox layout  

## Файлы проекта

- `DBSchemaDemo.dpr` - главный файл проекта Delphi
- `DBSchemaForm.pas` - код формы с генерацией HTML
- `DBSchemaForm.dfm` - форма Delphi

## Как использовать

### 1. Подключите TPixieHtmlView

Замените `TPanel` на `TPixieHtmlView` в файле `.dfm`:

```delphi
object PixieHtmlView: TPixieHtmlView  // Было: TPanel
  Left = 0
  Top = 0
  Width = 1200
  Height = 650
  Align = alClient
  ...
end
```

### 2. Загрузите HTML

В методе `GenerateDatabaseSchemaHTML` раскомментируйте загрузку:

```delphi
Stream := TStringStream.Create(HTML, TEncoding.UTF8);
try
  PixieHtmlView.LoadFromStream(Stream); // Раскомментируйте!
finally
  Stream.Free;
end;
```

Или используйте метод загрузки из строки, если он есть в вашем компоненте:
```delphi
PixieHtmlView.LoadFromString(HTML);
```

### 3. Настройте перетаскивание

**Вариант A: Перетаскивание внутри HTML (JavaScript)**
- Уже реализовано в HTML через JavaScript
- Таблицы можно двигать мышкой внутри контейнера
- SVG связи можно обновлять динамически

**Вариант B: Перетаскивание всего компонента (Delphi)**
- Обработчики `OnMouseDown`, `OnMouseMove`, `OnMouseUp` уже подключены
- Позволяет двигать всю панель с HTML по форме

## Структура HTML

```html
<div class="schema-container">
  <svg id="connections">
    <!-- SVG линии связей -->
  </svg>
  
  <div class="table-box" style="left: 50px; top: 50px;">
    <div class="table-header">Имя таблицы</div>
    <div class="table-columns">
      <div class="column pk">🔑 id: INT (PK)</div>
      <div class="column fk">🔗 user_id: INT (FK)</div>
    </div>
  </div>
</div>
```

## Стилизация

CSS классы для кастомизации:

- `.table-box` - контейнер таблицы (градиентный фон)
- `.table-header` - заголовок таблицы
- `.column` - строка с информацией о поле
- `.pk` - первичный ключ (золотой цвет)
- `.fk` - внешний ключ (зелёный цвет)
- `.connection-line` - линия связи SVG
- `.connection-arrow` - стрелка на конце связи

## Динамическое обновление связей

Для обновления SVG линий при перемещении таблиц добавьте в JavaScript:

```javascript
function updateConnections() {
  const usersTable = document.querySelector('[data-table="Users"]');
  const ordersTable = document.querySelector('[data-table="Orders"]');
  
  const usersRect = usersTable.getBoundingClientRect();
  const ordersRect = ordersTable.getBoundingClientRect();
  
  const x1 = usersRect.right;
  const y1 = usersRect.top + usersRect.height / 2;
  const x2 = ordersRect.left;
  const y2 = ordersRect.top + ordersRect.height / 2;
  
  // Обновите атрибуты SVG линии
  const line = document.querySelector('.connection-line');
  line.setAttribute('x1', x1);
  line.setAttribute('y1', y1);
  line.setAttribute('x2', x2);
  line.setAttribute('y2', y2);
}
```

## Расширение

Для добавления новых таблиц:

1. Добавьте HTML блок `.table-box` с уникальным `data-table`
2. Добавьте SVG линию связи в `<svg id="connections">`
3. При необходимости обновите JavaScript для отслеживания перемещения

## Требования

- Delphi (версия XE и выше рекомендуется)
- Компонент TPixieHtmlView или совместимый HTML рендерер
- VCL Forms Application

## Запуск

1. Откройте `DBSchemaDemo.dproj` в Delphi
2. Замените `TPanel` на `TPixieHtmlView`
3. Раскомментируйте загрузку HTML
4. Нажмите F9 для запуска

## Пример схемы

```
┌─────────────┐         ┌─────────────┐
│   Users     │───────▶│   Orders    │
│ ──────────  │         │ ──────────  │
│ 🔑 id       │         │ 🔑 id       │
│   username  │         │ 🔗 user_id  │
│   email     │         │   order_date│
└─────────────┘         └──────┬──────┘
                               │
                               ▼
                        ┌─────────────┐
                        │ OrderItems  │◀──────┐
                        │ ──────────  │       │
                        │ 🔑 id       │       │
                        │ 🔗 order_id │       │ 🔑 id
                        │ 🔗 product_id│      │   name
                        │   quantity  │       │   price
                        └─────────────┘       └─────────────┘
                              ▲               │   Products  │
                              │               └─────────────┘
```
