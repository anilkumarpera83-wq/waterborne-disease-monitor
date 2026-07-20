package com.hydrowatch.util;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.UUID;
import org.springframework.web.multipart.MultipartFile;

/** Safe, local upload helper for future evidence and laboratory-document uploads. */
public final class FileUtil {
    private FileUtil() { }

    public static String store(MultipartFile file, Path uploadDirectory) throws IOException {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("A non-empty file is required.");
        }
        Path directory = uploadDirectory.toAbsolutePath().normalize();
        Files.createDirectories(directory);
        String original = file.getOriginalFilename() == null ? "upload" : file.getOriginalFilename();
        String cleanName = Path.of(original).getFileName().toString().replaceAll("[^A-Za-z0-9._-]", "_");
        String storedName = UUID.randomUUID() + "-" + cleanName;
        Path target = directory.resolve(storedName).normalize();
        if (!target.startsWith(directory)) {
            throw new IllegalArgumentException("Invalid upload file name.");
        }
        try (InputStream source = file.getInputStream()) {
            Files.copy(source, target, StandardCopyOption.REPLACE_EXISTING);
        }
        return storedName;
    }
}
