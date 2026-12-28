package com.wansi.eems;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

public class MainTest {
    @Test public void appHasAGreeting() {
        Main classUnderTest = new Main();
        assertEquals("Hello World!", classUnderTest.getGreeting());
    }
}
