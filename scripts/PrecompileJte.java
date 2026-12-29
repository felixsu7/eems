import gg.jte.ContentType;
import gg.jte.TemplateEngine;
import gg.jte.resolve.DirectoryCodeResolver;
import java.nio.file.Path;

public final class PrecompileJte {
    public static void main(String[] args) {
        var resolver = new DirectoryCodeResolver(Path.of("app/src/main/jte"));
        var engine = TemplateEngine.create(
                resolver, Path.of("out/precompiled-jte-classes"),
                ContentType.Html,
                PrecompileJte.class.getClassLoader(),
                "gg.jte.generated.precompiled"
                );
        engine.setBinaryStaticContent(true);
        engine.precompileAll();
    }
}
