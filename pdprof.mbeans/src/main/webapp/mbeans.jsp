<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Comparator" %>
<%@ page import="java.net.URLDecoder" %>
<%@ page import="com.fasterxml.jackson.databind.ObjectMapper" %>
<%@ page import="com.fasterxml.jackson.databind.JsonNode" %>
<%@ page import="pdprof.mbeans.MBeans" %>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>mbeans</title>
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
    <style>
        .select2-container {
            font-size: 12px;
        }
        /* Sort buttons */
        .action-buttons {
            margin-top: 10px;
            display: flex;
            gap: 5px;
        }
    </style>
</head>
<body>

<div>
    <%
    Object mbeans = request.getAttribute("mbeans");
    List<Map<String, Object>> mbeansList = null;
    Map<String, Object> mbean = null;
    if (mbeans instanceof List) {
        mbeansList = (List<Map<String, Object>>) request.getAttribute("mbeans");
    } else if (mbeans instanceof Map) {
        mbean = (Map<String, Object>) request.getAttribute("mbeans");
    }

    List<String> urlList = new ArrayList<>();
    if (mbeansList != null) {
        for (Map<String, Object> map : mbeansList) {
            String url = (String) map.get("URL");            
            if (url != null) {
                urlList.add(url);
            }
        }
        String url = (String)request.getAttribute("url");
        if (url != null && url.length() > 28) {
            urlList.add(url);
        }
    } else {
        urlList.add((String)request.getAttribute("url"));
        MBeans.extractUrlsFromMBean(mbean, urlList);
    }
    urlList.sort(Comparator.naturalOrder());
    %>
<div class="container">
<form action="info" method="get">
    <select id="url-search-select" name="url" style="font-size: 9px;">
    <option value="/IBMJMXConnectorREST/mbeans">/IBMJMXConnectorREST/mbeans</option>
    <% 
        int mbeanUrlLength = Integer.MAX_VALUE;
        if (request.getAttribute("url") != null) {
            mbeanUrlLength = ((String)request.getAttribute("url")).length();
        }
        for (String url : urlList) { %>
        <option value="<%= url %>">
            <% 
            if (url != null && url.length() > mbeanUrlLength) {
                url = URLDecoder.decode(url.substring(mbeanUrlLength+1), "UTF-8");
            } else if (url != null && url.length() > 28) {
                url = URLDecoder.decode(url.substring(28));
            } 
            %>
            <%=url %></option>
    <% } %>
</select>
</div>
<hr>

<div class="action-buttons">
    <input type="submit" value="GET"/>
    <button type="button" id="copy-btn">COPY</button>
</div>

</form>
<%  
ObjectMapper mapper = new ObjectMapper();
String prettyJson = mapper.writerWithDefaultPrettyPrinter().writeValueAsString(request.getAttribute("mbeans"));
%>
<pre><%=prettyJson%></pre>
</div>

<script>
$(document).ready(function() {
    // set select element id content as Select2
    $('#url-search-select').select2({
        placeholder: "Find URL...",
        allowClear: true // 選択をクリアするボタンを表示
    });

    // Action of COPY button
    $('#copy-btn').on('click', function() {
        var selectedValue = $('#url-search-select').val();
        
        if (!selectedValue) {
            alert('URL is not selected to copy ');
            return;
        }
        navigator.clipboard.writeText(selectedValue).then(function() {
            var $btn = $('#copy-btn');
            var originalText = $btn.text();
            $btn.text('Copied！').prop('disabled', true);
            
            setTimeout(function() {
                $btn.text(originalText).prop('disabled', false);
            }, 1500);
        }).catch(function(err) {
            alert('Failed to copy: ' + err);
        });
    });
});
</script>
</body>
</html>