package com.wansi.eems;

import io.javalin.Javalin;

public class Main {
  public static void main(String[] args) {
    Javalin.create(
            config -> {
              config.routes.get("/", ctx -> ctx.result("Javalin OK"));
            })
        .start(7070);
  }
}
