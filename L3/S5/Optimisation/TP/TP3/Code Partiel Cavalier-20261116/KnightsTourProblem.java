import java.util.ArrayList;
import java.util.List;

public class KnightsTourProblem {
    private final int NB_CANIBALS;
    private final int NB_MISSIONAIRES;
    private final int PLACES_BOAT;

    public KnightsTourProblem(int n, int m,int b){
        if (n <= 0 || m <= 0){
            throw new IllegalArgumentException("Number of cannibals and missionary must be positive.");
        }
        this.NB_CANIBALS=n;
        this.NB_MISSIONAIRES=m;
        this.PLACES_BOAT=b;
    }
    
    /** Retourne l'état initial : une grille vide avec le cavalier sur un coin */
    public State initialState(){
        return new State(3, 3, 1,0);
    }

    /** Retourne la liste des actions */
    public List<Action> actions(){
        List<Action> l=new ArrayList<KnightsTourProblem.Action>();
        for (int i = 0; i <= 2; i++) {
            for (int j = 0; j <= 2; j++) {
                for (int k = 0; k <= 1; k++) {
                    if((i+j)<=2 && (i+j)>0) {
                        int signe=(int)Math.pow(-1, k);
                        l.add(new Action(signe*i, signe*j,-signe));}
                }
            }
        }
        return l;
    }

    /** Vérifie si l'état est terminal */
    public boolean isGoalState(State state){
        return state.getC()==0 && state.getM()==0 && state.getB()==0;
    }


    /** Retourne l'état successeur après avoir appliqué une action */
    public State succession(State state, Action action){
        return new State(state.getC()+ action.dc,state.getM()+ action.dm,state.getB()+ action.db, state.getScore()+action.cout());
    }

    public int getNB_CANIBALS() {
        return NB_CANIBALS;
    }
    public int getNB_MISSIONAIRES() {
        return NB_MISSIONAIRES;
    }
    public int getPLACES_BOAT() {
        return PLACES_BOAT;
    }

    class Action {
        public final int dc;
        public final int dm;
        public final int db;
        
        public Action(int nbCan, int nbMiss,int boat){
            this.dc = nbCan;
            this.dm = nbMiss;
            this.db = boat;
        }

        /** Coût de l'action (toujours 1 dans ce problème) */
        public int cout(){
            return 1;
        }
        @Override
        public String toString() {
            return "(%d,%d,%d)".formatted(this.dc,this.dm,this.db);
        }


    }

}
