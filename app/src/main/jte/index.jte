@import com.wansi.eems.Main.Item
@import java.util.List
@param List<Item> items

<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="description" content="" />
    <title>EEMS</title>
    <link rel="stylesheet" href="css/style.css" />
  </head>

  <body>
    <h1>Items (${items.size()})</h1>

    <form method="post" action="/items">
      <input type="text" name="label" placeholder="New item" required />
      <button type="submit">Add</button>
    </form>

    @if(items.isEmpty())
    <p>No items yet.</p>
    @else
    <ul>
        @for(Item item : items)
        <li>#${item.id()}: ${item.label()}</li>
        @endfor
    </ul>
    @endif
  </body>
</html>
