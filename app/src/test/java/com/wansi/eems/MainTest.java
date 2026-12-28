package com.wansi.eems;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

public class MainTest {
  @Test
  public void appHasAGreeting() {
    Main classUnderTest = new Main();
    assertEquals("Hello World!", classUnderTest.getGreeting());
  }
}
