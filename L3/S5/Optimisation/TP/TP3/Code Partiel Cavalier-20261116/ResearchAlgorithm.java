import java.util.HashMap;
import java.util.LinkedList;
import java.util.List;

public class ResearchAlgorithm {

    public static List<Node> search(KnightsTourProblem problem){
        int counter = 0;
        List<Node> frontier = new LinkedList<>();
        Node root = new Node(problem.initialState(), null, null);
        frontier.add(root);
        List<Node> all_path= new LinkedList<>();
        
        while(!frontier.isEmpty()){
            Node currentNode = frontier.remove(0);
            counter += 1;
            if (problem.isGoalState(currentNode.getState())){
                System.out.println("Found a solution after evaluating " + counter + " nodes.");
                all_path.add(currentNode);
            }
            else frontier.addAll(currentNode.expand(problem));
        }
        return all_path;
    }

    public static List<Node> dfs(KnightsTourProblem problem){
        int counter = 0;
        List<Node> frontier = new LinkedList<>();
        Node root = new Node(problem.initialState(), null, null);
        frontier.add(root);
        List<Node> all_path= new LinkedList<>();
        
        while(!frontier.isEmpty()){
            Node currentNode = frontier.remove(0);
            counter += 1;
            if (problem.isGoalState(currentNode.getState())){
                System.out.println("Found a solution after evaluating " + counter + " nodes.");
                all_path.add(currentNode);
            }
            else frontier.addAll(0,currentNode.expand(problem));
        }
        return all_path;
    
    }

    public static Node dfs(KnightsTourProblem problem,int l){
        int counter = 0;
        List<Node> frontier = new LinkedList<>();


        Node root = new Node(problem.initialState(), null, null);
        frontier.add(root);

        
        while(!frontier.isEmpty()){
            Node currentNode = frontier.remove(0);
            counter += 1;
                if (problem.isGoalState(currentNode.getState())){
                    System.out.println("Found a solution after evaluating " + counter + " nodes.");
                    return currentNode;
                }
                else if(currentNode.getState().getScore()<l) frontier.addAll(0,currentNode.expand(problem));
            
        }
        return null;
    
    }

    public static Node iterated_dfs(KnightsTourProblem problem){
        Node solution;
        int i=9;
        do {
            i++;
            solution=dfs(problem, i);
            System.out.println(i);
        } while (solution == null);
        return solution;
    }

    
}
