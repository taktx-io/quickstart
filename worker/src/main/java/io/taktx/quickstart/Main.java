package io.taktx.quickstart;

import io.quarkus.runtime.Quarkus;
import io.quarkus.runtime.annotations.QuarkusMain;
import io.taktx.client.annotation.Deployment;

/**
 * Entry point for the TaktX quickstart worker.
 *
 * The {@link Deployment} annotation deploys all BPMN files found on the classpath
 * under {@code bpmn/} to the running TaktX engine on startup.
 */
@QuarkusMain
@Deployment(resources = "classpath:bpmn/*.bpmn")
public class Main {

    public static void main(String... args) {
        Quarkus.run(args);
    }
}
