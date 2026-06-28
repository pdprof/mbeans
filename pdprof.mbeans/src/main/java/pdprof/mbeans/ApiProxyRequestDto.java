package pdprof.mbeans;

public class ApiProxyRequestDto {
    private String url;
    private String method;
    private String body;

    public ApiProxyRequestDto() {}

    public String getUrl() { return url; }
    public void setUrl(String url) { this.url = url; }

    public String getMethod() { return method; }
    public void setMethod(String method) { this.method = method; }

    public String getBody() { return body; }
    public void setBody(String body) { this.body = body; }
}