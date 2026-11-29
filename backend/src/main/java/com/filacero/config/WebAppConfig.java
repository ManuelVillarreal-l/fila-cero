package com.filacero.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.Resource;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import org.springframework.web.servlet.resource.PathResourceResolver;

import java.io.IOException;

/**
 * Sirve la aplicación web (React) desde el mismo servicio cuando el build del frontend
 * se copia en classpath:/static. Las rutas de la app (/kiosco/1, /pantalla/1, /asesor...)
 * devuelven index.html para que el enrutador de React las resuelva.
 * En local, sin carpeta static, no cambia nada.
 */
@Configuration
public class WebAppConfig implements WebMvcConfigurer {

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registro) {
        registro.addResourceHandler("/**")
                .addResourceLocations("classpath:/static/")
                .resourceChain(true)
                .addResolver(new PathResourceResolver() {
                    @Override
                    protected Resource getResource(String ruta, Resource ubicacion) throws IOException {
                        Resource pedido = ubicacion.createRelative(ruta);
                        if (pedido.exists() && pedido.isReadable()) {
                            return pedido;
                        }
                        if (ruta.startsWith("api/") || ruta.startsWith("v3/") || ruta.startsWith("swagger-ui")
                                || ruta.contains(".")) {
                            return null;
                        }
                        Resource inicio = new ClassPathResource("/static/index.html");
                        return inicio.exists() ? inicio : null;
                    }
                });
    }
}
