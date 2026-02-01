package demo.http;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class HttpExampleTest {
  @Test
  void buildsTargetUrl() {
    HttpExample example = new HttpExample();
    String target = example.buildRequestTarget("https://example.com/api");
    assertEquals("https://example.com/api", target);
  }
}
