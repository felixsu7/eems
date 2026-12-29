package com.wansi.eems;

import io.javalin.Javalin;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.atomic.AtomicInteger;
import org.thymeleaf.templateresolver.FileTemplateResolver;
import org.thymeleaf.TemplateEngine;
import io.javalin.rendering.template.JavalinThymeleaf;

public final class Main {
  public record Item(int id, String label) {}

  public static void main(String[] args) {
    var nextId = new AtomicInteger(1);
    var items = new CopyOnWriteArrayList<Item>(List.of(new Item(nextId.get(), "First item!")));

    var resolver = new FileTemplateResolver();
    resolver.setPrefix("app/src/main/resources/templates/");
    resolver.setSuffix(".html");
    resolver.setTemplateMode("HTML");
    resolver.setCharacterEncoding("UTF-8");
    resolver.setCacheable(false); // true + ClassLoaderTemplateResolver in prod

    var engine = new TemplateEngine();
    engine.setTemplateResolver(resolver);

    Javalin.create(
            config -> {
              config.fileRenderer(new JavalinThymeleaf(engine));
              config.routes.get(
                  "/", ctx -> ctx.render("index.html", Map.of("items", List.copyOf(items))));
            })
        .start("127.0.0.1", 7070);
  }
}
