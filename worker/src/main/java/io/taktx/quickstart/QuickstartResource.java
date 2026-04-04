package io.taktx.quickstart;

import com.fasterxml.jackson.databind.node.TextNode;
import io.taktx.client.TaktXClient;
import io.taktx.dto.VariablesDTO;
import jakarta.inject.Inject;
import jakarta.ws.rs.DefaultValue;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.QueryParam;
import jakarta.ws.rs.core.MediaType;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * REST endpoint used by {@code start-process.sh} to trigger process instances.
 *
 * <p>Example:
 * <pre>
 *   curl -X POST "http://localhost:8081/quickstart/start?count=5"
 *   curl -X POST "http://localhost:8081/quickstart/start?count=3&amp;name=Alice"
 * </pre>
 */
@Path("/quickstart")
public class QuickstartResource {

    private static final Logger logger = LoggerFactory.getLogger(QuickstartResource.class);

    @Inject
    TaktXClient taktXClient;

    /**
     * Starts one or more instances of the {@code quickstart} process.
     *
     * @param count number of instances to start (default: 1)
     * @param name  optional value passed to the "say-hello" task as the {@code name} variable
     * @return list of new process instance IDs
     */
    @POST
    @Path("/start")
    @Produces(MediaType.APPLICATION_JSON)
    public List<String> startProcesses(
            @QueryParam("count") @DefaultValue("1") int count,
            @QueryParam("name") String name) {

        VariablesDTO variables = VariablesDTO.empty();
        if (name != null && !name.isBlank()) {
            variables.put("name", TextNode.valueOf(name));
        }

        List<String> ids = new ArrayList<>();
        for (int i = 0; i < count; i++) {
            UUID id = taktXClient.startProcess("quickstart", variables);
            ids.add(id.toString());
            logger.info("Started process instance: {}", id);
        }
        logger.info("Started {} quickstart process instance(s)", count);
        return ids;
    }
}
