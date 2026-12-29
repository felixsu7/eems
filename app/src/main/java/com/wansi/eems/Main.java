package com.wansi.eems;

import gg.jte.ContentType;
import gg.jte.TemplateEngine;
import gg.jte.resolve.DirectoryCodeResolver;
import io.javalin.Javalin;
import io.javalin.rendering.template.JavalinJte;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.atomic.AtomicInteger;

public final class Main {
  public record Item(int id, String label) {}

  public static void main(String[] args) {
    var nextId = new AtomicInteger(1);
    var items = new CopyOnWriteArrayList<Item>(List.of(new Item(nextId.get(), "First item!")));

    var resolver = new DirectoryCodeResolver(Path.of("app/src/main/jte"));
    var jte = TemplateEngine.create(resolver, Path.of("out/jte-classes"), ContentType.Html);

    Javalin.create(
            config -> {
              config.fileRenderer(new JavalinJte(jte));
              config.routes.get(
                  "/", ctx -> ctx.render("index.jte", Map.of("items", List.copyOf(items))));
              config.routes.post(
                  "/items",
                  ctx -> {
                    String raw = ctx.formParam("label");
                    if (raw != null && !raw.isBlank()) {
                      items.add(new Item(nextId.incrementAndGet(), raw.strip()));
                    }
                    ctx.redirect("/");
                  });
            })
        .start("127.0.0.1", 7070);
  }
}
