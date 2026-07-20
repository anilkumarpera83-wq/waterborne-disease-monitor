package com.hydrowatch.util;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/** Email integration seam. It logs notifications until an SMTP provider is configured. */
@Component
public class EmailUtil {
    private static final Logger log = LoggerFactory.getLogger(EmailUtil.class);

    public boolean send(String recipient, String subject, String message) {
        if (recipient == null || recipient.isBlank()) {
            return false;
        }
        log.info("Email notification queued for {}: {}", recipient, subject);
        return true;
    }
}
