package pdprof.mbeans;

import java.util.List;
import java.util.Map;

import javax.ws.rs.client.Client;
import javax.ws.rs.client.ClientBuilder;
import javax.ws.rs.client.Entity;
import javax.ws.rs.client.WebTarget;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;


public class ApiProxy {
	
	public static Object post(String host, int port, String path, String authorization, Object requestBody) {
		String baseUrl = "https://" + host + ":" + port; 
        Client client = ClientBuilder.newClient().property("com.ibm.ws.jaxrs.client.disableCNCheck", "true");
        WebTarget target = client.target(baseUrl).path(path);
        Response responseData = target.request(MediaType.APPLICATION_JSON).header("Authorization", authorization)
                                  .post(Entity.json(requestBody));
        Object value = new String("No data");
        if (responseData.getStatus() == 200) {
            Object rawEntity = responseData.readEntity(Object.class);
            
            if (rawEntity instanceof List) {
                List<Map<String, Object>> list = (List<Map<String, Object>>) rawEntity;
                value = list;                 
            } else if (rawEntity instanceof Map) {
                Map<String, Object> map = (Map<String, Object>) rawEntity;
                value = map;
            } else {
                value = rawEntity;
                System.out.println("★Reponse is unexpected type: " + rawEntity.getClass().getName());
            }
            
        } else {
            value = responseData.getStatus();
        }
        return value;
	}

}