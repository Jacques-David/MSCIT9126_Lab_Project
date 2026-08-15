import java.rmi.Naming;

public class CalcClient {
    public static void main(String[] args) {
        try {
            Calc calc = (Calc) Naming.lookup("rmi://localhost:1099/CalcService");
            int a = 10, b = 5;
            System.out.println(a + " + " + b + " = " + calc.add(a, b));
            System.out.println(a + " - " + b + " = " + calc.subtract(a, b));
            System.out.println(a + " * " + b + " = " + calc.multiply(a, b));
            System.out.println(a + " / " + b + " = " + calc.divide(a, b));
            try { calc.divide(10, 0); }
            catch (Exception error) { System.out.println("Expected exception: " + error.getMessage()); }
        } catch (Exception error) {
            error.printStackTrace();
        }
    }
}
