import java.util.ArrayList;
import java.util.List;

public class KnightsTourProblem {
    private final int NB_ROWS;
    private final int NB_COLS;

    public KnightsTourProblem(int n, int m){
        if (n <= 0 || m <= 0){
            throw new IllegalArgumentException("Number of rows and columns must be positive.");
        }
        this.NB_ROWS = n;
        this.NB_COLS = m;
    }
    
    /** Retourne l'état initial : une grille vide avec le cavalier sur un coin */
    public State initialState(){
        int [][] grille = new int [this.NB_ROWS][this.NB_ROWS];
        for(int i=0;i<this.NB_ROWS;i++){
            for(int j=0;j<this.NB_ROWS;j++){
                grille[i][j]=0;
            }
        }
        grille[0][0]=2;
        return new State(grille, new Position(),0);
    }

    /** Retourne la liste des actions */
    public List<Action> actions(){
        List<Action> action_list= new ArrayList<KnightsTourProblem.Action>();
        for (int a = 0; a < 2; a++) {// ajoute tout les coup du cavalier
            for (int b = 0; b < 2; b++) {
                for (int i = 0; i < 2; i++) {
                    action_list.add(new Action( (int)Math.pow(-1,a)*(1+i), (int)Math.pow(-1,b)*(1+(1-i)) ) );      
                }
            }
        }
        return action_list;
    }

    /** Vérifie si l'état est terminal */
    public boolean isGoalState(State state){
        int[][] grille = state.getBoard();
        return (state.getScore()==24) &&(grille[1][2]==2 || grille[2][1]==2); //si tous visiter et je finis sur al case [2][1] ou [1][2] alors en 1 coup je peux finir en [0][0]
    }


    /** Retourne l'état successeur après avoir appliqué une action */
    public State succession(State state, Action action){
        Position current_pos=state.getKnight();
        int[][] grille=state.getBoard();

        int [][] copy_grille = new int[NB_ROWS][NB_COLS];
        for (int i = 0; i < NB_ROWS; i++) {
            for (int j = 0; j < NB_ROWS; j++) {
                copy_grille[i][j]=grille[i][j];
            }
        }


        copy_grille[current_pos.x][current_pos.y]=1; // met a visiter l'ancienne case du cavalier
        Position next_pos=current_pos.move(action.dx, action.dy); // bouge le cavalier selon l'action
        copy_grille[next_pos.x][next_pos.y]=2;

        return new State(copy_grille, next_pos, state.getScore()+action.cout());
    }


    class Action {
        public final int dx;
        public final int dy;
        
        public Action(int nbRows, int nbCols){
            this.dx = nbRows;
            this.dy = nbCols;
        }

        /** Coût de l'action (toujours 1 dans ce problème) */
        public int cout(){
            return 1;
        }
        @Override
        public String toString() {
            return "(%d,%d)".formatted(this.dx,this.dy);
        }
    }
}
