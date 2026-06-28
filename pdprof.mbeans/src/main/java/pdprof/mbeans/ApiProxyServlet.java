package pdprof.mbeans;

import java.io.BufferedReader;
import java.io.IOException;
import java.net.http.HttpRequest;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.fasterxml.jackson.databind.ObjectMapper;

@WebServlet(urlPatterns="/api-proxy")
public class ApiProxyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
     */
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

    }

    /**
     * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
     */
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        ApiProxyRequestDto proxyReq = objectMapper.readValue(request.getInputStream(), ApiProxyRequestDto.class);

        String targetUrl = proxyReq.getUrl();
        String method = (proxyReq.getMethod() != null) ? proxyReq.getMethod().toUpperCase() : "GET";
        String body = proxyReq.getBody();

        if (targetUrl == null || targetUrl.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Target URL is missing.");
            return;
        }

        Object mbeans = null;
        switch (method) {
            case "GET":
                mbeans = MBeans.list(request.getServerName(), request.getServerPort(), targetUrl, request.getHeader("Authorization"));
                break;
            case "POST":
                mbeans = ApiProxy.post(request.getServerName(), request.getServerPort(), targetUrl, request.getHeader("Authorization"), body);
                break;
            default:
                mbeans = MBeans.list(request.getServerName(), request.getServerPort(), targetUrl, request.getHeader("Authorization"));
                break;
        }
        ObjectMapper mapper = new ObjectMapper();
        String prettyJson = mapper.writerWithDefaultPrettyPrinter().writeValueAsString(mbeans);
        response.setContentType("application/json");
        response.getWriter().append(prettyJson);
    }

}
