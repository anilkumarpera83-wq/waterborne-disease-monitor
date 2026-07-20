package com.hydrowatch.reports;

import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.Map;
import org.springframework.stereotype.Component;

/**
 * Lightweight report renderer with no native PDF dependency. The returned text
 * is deliberately portable and can be fed to a full PDF provider later.
 */
@Component
public class PdfGenerator {
    public byte[] generateSummary(String title, Map<String, ?> values) {
        StringBuilder report = new StringBuilder(title == null ? "HydroWatch Report" : title)
                .append("\nGenerated: ").append(LocalDateTime.now()).append("\n\n");
        values.forEach((key, value) -> report.append(key).append(": ").append(value).append("\n"));
        return report.toString().getBytes(StandardCharsets.UTF_8);
    }
}
