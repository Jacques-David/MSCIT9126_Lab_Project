import java.rmi.Naming;
import java.rmi.registry.LocateRegistry;

public class CalcServer {
    public static void main(String[] args) {
        try {
            LocateRegistry.createRegistry(1099);
            Naming.rebind("rmi://localhost:1099/CalcService", new CalcImpl());
            System.out.println("Calculator RMI server ready on port 1099");
        } catch (Exception error) {
            error.printStackTrace();
        }
    }
}
