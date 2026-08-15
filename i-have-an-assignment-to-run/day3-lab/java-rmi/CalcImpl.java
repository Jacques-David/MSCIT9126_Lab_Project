import java.rmi.RemoteException;
import java.rmi.server.UnicastRemoteObject;

public class CalcImpl extends UnicastRemoteObject implements Calc {
    protected CalcImpl() throws RemoteException { super(); }
    public int add(int a, int b) { return a + b; }
    public int subtract(int a, int b) { return a - b; }
    public int multiply(int a, int b) { return a * b; }
    public int divide(int a, int b) throws RemoteException {
        if (b == 0) throw new RemoteException("Division by zero");
        return a / b;
    }
}
