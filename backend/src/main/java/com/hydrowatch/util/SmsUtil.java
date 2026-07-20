package com.hydrowatch.util;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/** SMS integration seam. It is safe to use without a third-party provider. */
@Component
public class SmsUtil {
    private static final Logger log = LoggerFactory.getLogger(SmsUtil.class);

    public boolean send(String phoneNumber, String message) {
        if (phoneNumber == null || phoneNumber.isBlank()) {
            return false;
        }
        log.info("SMS notification queued for {}", phoneNumber);
        return true;
    }
}
