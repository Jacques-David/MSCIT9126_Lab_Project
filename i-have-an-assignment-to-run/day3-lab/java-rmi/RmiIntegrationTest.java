import java.rmi.registry.LocateRegistry;
import java.rmi.registry.Registry;
import java.rmi.server.UnicastRemoteObject;

public class RmiIntegrationTest {
    public static void main(String[] args) throws Exception {
        final int port = 2099;
        Registry registry = LocateRegistry.createRegistry(port);
        CalcImpl service = new CalcImpl();

        try {
            registry.rebind("CalcService", service);
            Calc client = (Calc) LocateRegistry.getRegistry("localhost", port)
                    .lookup("CalcService");

            require(client.add(10, 5) == 15, "addition");
            require(client.subtract(10, 5) == 5, "subtraction");
            require(client.multiply(10, 5) == 50, "multiplication");
            require(client.divide(10, 5) == 2, "division");

            try {
                client.divide(10, 0);
                throw new AssertionError("division by zero should fail");
            } catch (Exception expected) {
                if (!expected.getMessage().contains("Division by zero")) {
                    throw expected;
                }
            }

            System.out.println("RMI integration test passed: all calculator calls verified");
        } finally {
            UnicastRemoteObject.unexportObject(service, true);
            UnicastRemoteObject.unexportObject(registry, true);
        }
    }

    private static void require(boolean condition, String operation) {
        if (!condition) {
            throw new AssertionError("Unexpected result for " + operation);
        }
    }
}
