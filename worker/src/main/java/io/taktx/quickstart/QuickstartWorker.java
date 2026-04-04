package io.taktx.quickstart;

import io.quarkus.runtime.Startup;
import io.taktx.client.annotation.AckStrategy;
import io.taktx.client.annotation.JobWorker;
import io.taktx.client.annotation.ThreadingStrategy;
import jakarta.enterprise.context.ApplicationScoped;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Quickstart worker that handles the {@code say-hello} service task.
 *
 * <p>The {@link JobWorker} annotation registers this method as a handler for all
 * external tasks with type {@code say-hello}. When a process instance reaches the
 * "Say Hello" service task, TaktX routes the trigger here via Kafka.
 *
 * <p>The worker reads an optional {@code name} process variable (defaulting to
 * {@code "World"}), builds a greeting, logs it, and returns a {@code greeting}
 * output variable that becomes available to the rest of the process.
 */
@Startup
@ApplicationScoped
public class QuickstartWorker {

    private static final Logger logger = LoggerFactory.getLogger(QuickstartWorker.class);

    @JobWorker(
            type = "say-hello",
            autoComplete = true,
            threadingStrategy = ThreadingStrategy.VIRTUAL_THREAD_FIRE_AND_FORGET,
            ackStrategy = AckStrategy.IMPLICIT)
    public Map<String, Object> sayHello(Map<String, Object> allVariables) {
        Object nameVar = allVariables != null ? allVariables.get("name") : null;
        String who = (nameVar != null && !nameVar.toString().isBlank()) ? nameVar.toString() : "World";
        String greeting = "Hello, " + who + "!";
        logger.info("say-hello: {}", greeting);
        return Map.of("greeting", greeting);
    }
}
