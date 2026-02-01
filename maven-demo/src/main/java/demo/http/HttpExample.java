package demo.http;

import org.apache.http.client.methods.HttpGet;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;

public final class HttpExample {
  public String buildRequestTarget(String url) {
    try (CloseableHttpClient client = HttpClients.createDefault()) {
      HttpGet request = new HttpGet(url);
      return request.getURI().toString();
    } catch (Exception ex) {
      throw new RuntimeException("Failed to build request", ex);
    }
  }
}
