import java.util.List;

public class Exercise {
    public static void main(String[] args) {
        System.out.println("Hello, this program should solve the Knights Tour!");
        int NB_ROWS = 5;
        int NB_COLS = 5;
        KnightsTourProblem problem = new KnightsTourProblem(NB_ROWS, NB_COLS);
        /*
        State state=problem.initialState();
        List<KnightsTourProblem.Action> action =problem.actions();
        System.out.println(problem.succession(state, action.get(0)));
        */
        Node solutionNode = ResearchAlgorithm.iterated_dfs(problem);
        if (solutionNode != null) {
            System.out.printf("Search has found a solution\n");
            //solutionNode.printSolution();
        } else {
            System.out.println("Could not find a solution.");
        }
    }
}
