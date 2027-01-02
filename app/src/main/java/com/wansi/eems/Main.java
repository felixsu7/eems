package com.wansi.eems;

import io.javalin.Javalin;
import io.javalin.http.HttpStatus;
import io.javalin.http.sse.SseClient;
import io.javalin.http.staticfiles.Location;
import io.javalin.rendering.template.JavalinThymeleaf;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;
import org.thymeleaf.TemplateEngine;
import org.thymeleaf.templateresolver.FileTemplateResolver;

public final class Main {
  public static void main(String[] args) {
    // TODO ClassLoaderTemplateResolver
    var resolver = new FileTemplateResolver();
    resolver.setPrefix("app/src/main/resources/templates/");
    resolver.setSuffix(".html");
    resolver.setTemplateMode("HTML");
    resolver.setCharacterEncoding("UTF-8");
    resolver.setCacheable(false);

    var engine = new TemplateEngine();
    engine.setTemplateResolver(resolver);

    var reloadVersion = new AtomicLong(0);
    var clients = ConcurrentHashMap.<SseClient>newKeySet();

    Javalin.create(
            config -> {
              // TODO Location.CLASSPATH
              config.staticFiles.add(staticFiles -> {
                staticFiles.hostedPath = "/assets";
                staticFiles.directory = "app/src/main/resources/assets";
                staticFiles.location = Location.EXTERNAL;
                // staticFiles.precompress = false;
              });
              config.fileRenderer(new JavalinThymeleaf(engine));
              config.routes.get("/old", ctx -> ctx.redirect("/new", HttpStatus.FOUND));
              config.routes.sse(
                  "/__reload",
                  client -> {
                    client.keepAlive();
                    clients.add(client);
                    client.onClose(() -> clients.remove(client));
                    client.sendEvent("init", String.valueOf(reloadVersion.get()));
                  });
              // Our own mini version of hot-reload.
              config.routes.post(
                  "/__reload",
                  ctx -> {
                    String version = String.valueOf(reloadVersion.incrementAndGet());
                    clients.removeIf(client -> {
                      try {
                        client.sendEvent("change", version);
                        return false;
                      } catch (Exception e) {
                        return true;
                      }
                    });
                    ctx.status(204);
                  });

              config.routes.get("/", ctx -> ctx.render("index.html"));
              config.routes.get("/dashboard", ctx -> ctx.render("dashboard.html"));
            })
        .start("0.0.0.0", 7070);
  }
}
