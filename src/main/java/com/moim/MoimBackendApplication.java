package com.moim;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class MoimBackendApplication {

    public static void main(String[] args) {
        SpringApplication.run(MoimBackendApplication.class, args);
    }
}
