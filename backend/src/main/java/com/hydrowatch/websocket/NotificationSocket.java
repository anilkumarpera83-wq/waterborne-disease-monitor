package com.hydrowatch.websocket;

import com.hydrowatch.dto.AlertDTO;
import java.util.concurrent.atomic.AtomicReference;
import org.springframework.stereotype.Component;

/**
 * Notification hand-off point. Keeping it independent of a broker means the
 * REST API starts normally in local development; a STOMP adapter can subscribe
 * to this component when real-time delivery is enabled.
 */
@Component
public class NotificationSocket {
    private final AtomicReference<AlertDTO> latestAlert = new AtomicReference<>();

    public void publish(AlertDTO alert) {
        latestAlert.set(alert);
    }

    public AlertDTO getLatestAlert() {
        return latestAlert.get();
    }
}
