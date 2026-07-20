package com.hydrowatch.reports;

import java.nio.charset.StandardCharsets;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Component;

/** Produces CSV bytes compatible with spreadsheet applications without extra dependencies. */
@Component
public class ExcelGenerator {
    public byte[] generateCsv(List<String> headers, Collection<? extends List<?>> rows) {
        StringBuilder csv = new StringBuilder(String.join(",", headers)).append("\n");
        for (List<?> row : rows) {
            for (int index = 0; index < row.size(); index++) {
                if (index > 0) {
                    csv.append(',');
                }
                csv.append(escape(row.get(index)));
            }
            csv.append("\n");
        }
        return csv.toString().getBytes(StandardCharsets.UTF_8);
    }

    public byte[] generateSummary(Map<String, ?> values) {
        return generateCsv(List.of("Metric", "Value"), values.entrySet().stream()
                .map(entry -> List.of(entry.getKey(), String.valueOf(entry.getValue())))
                .toList());
    }

    private String escape(Object value) {
        String text = value == null ? "" : String.valueOf(value);
        return '"' + text.replace("\"", "\"\"") + '"';
    }
}
