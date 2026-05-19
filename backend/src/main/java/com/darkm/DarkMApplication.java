package com.darkm;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;

/**
 * 외장 Tomcat(WAR 배포) + 내장 Tomcat(mvn spring-boot:run) 모두 지원.
 */
@SpringBootApplication
public class DarkMApplication extends SpringBootServletInitializer {

    @Override
    protected SpringApplicationBuilder configure(SpringApplicationBuilder builder) {
        return builder.sources(DarkMApplication.class);
    }

    public static void main(String[] args) {
        SpringApplication.run(DarkMApplication.class, args);
    }
}
