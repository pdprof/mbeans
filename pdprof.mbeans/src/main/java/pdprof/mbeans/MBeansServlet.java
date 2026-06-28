package pdprof.mbeans;

import java.io.IOException;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(urlPatterns="/info")
public class MBeansServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    /**
     * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
     */
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String url = request.getParameter("url");
        request.setAttribute("url", url);
        Object mbeans = null;
        if (url == null) {
            mbeans = MBeans.list(request.getServerName(), request.getServerPort(), request.getHeader("Authorization"));
        } else {
            mbeans = MBeans.list(request.getServerName(), request.getServerPort(), url, request.getHeader("Authorization"));
        } 
        request.setAttribute("mbeans", mbeans);
        RequestDispatcher dispatcher = request.getRequestDispatcher("mbeans.jsp");
        dispatcher.forward(request, response);
    }

    /**
     * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
     */
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}
