package pdprof.mbeans;

import java.util.List;
import java.util.Map;

import javax.ws.rs.client.Client;
import javax.ws.rs.client.ClientBuilder;
import javax.ws.rs.client.WebTarget;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

public class MBeans {

    public static String defaultPath = "/IBMJMXConnectorREST/mbeans";

    public static Object list(String host, int port, String authorization) {
        return list(host, port, defaultPath, authorization);
    }
	
	public static Object list(String host, int port, String path, String authorization) {
		String baseUrl = "https://" + host + ":" + port; 
        Client client = ClientBuilder.newClient().property("com.ibm.ws.jaxrs.client.disableCNCheck", "true");
        WebTarget target = client.target(baseUrl).path(path);
        Response responseData = target.request(MediaType.APPLICATION_JSON).header("Authorization", authorization)
                                  .get();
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

    /**
     * extract URLs from MBean object, and add them to the list.
     */
    public static void extractUrlsFromMBean(Object mbean, List<String> urlList) {
        ObjectMapper mapper = new ObjectMapper();
        JsonNode rootNode = mapper.valueToTree(mbean);
        addUrlIfPresent(rootNode.get("attributes_URL"), urlList);
        extractUrlsFromArray(rootNode.get("attributes"), urlList);
        extractUrlsFromArray(rootNode.get("operations"), urlList);
    }

    /**
     * 指定された配列ノード内の各オブジェクトから "URL" を抽出してリストに追加するソッド
     */
    private static void extractUrlsFromArray(JsonNode arrayNode, List<String> urlList) {
        if (arrayNode != null && arrayNode.isArray()) {
            for (JsonNode item : arrayNode) {
                addUrlIfPresent(item.get("URL"), urlList);
            }
        }
    }

    /**
     * テキストノードが存在する場合にのみリストに追加するヘルパーメソッド
     */
    private static void addUrlIfPresent(JsonNode node, List<String> urlList) {
        if (node != null && !node.isNull() && node.isTextual()) {
            urlList.add(node.asText());
        }
    }

}
