package com.hydrowatch;

import com.hydrowatch.config.JwtConfig;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

@SpringBootApplication
@EnableConfigurationProperties(JwtConfig.class)
public class HydroWatchApplication {
    public static void main(String[] args) {
        SpringApplication.run(HydroWatchApplication.class, args);
    }
}
