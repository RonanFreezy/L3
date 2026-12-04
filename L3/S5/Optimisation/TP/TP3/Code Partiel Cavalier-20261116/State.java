public class State {
    private final int c;
    private final int m;
    private final int b;
    private final int score;

    public State(int c,int m,int b,int score){
        this.c=c;
        this.m=m;
        this.b=b;
        this.score=score;
    }

    public int getC() {
        return c;
    }
    public int getM() {
        return m;
    }
    public int getB() {
        return b;
    }
    public int getScore() {
        return score;
    }


    @Override
    public String toString() {
        return "(%d,%d,%d)".formatted(this.c,this.m,this.b);
    }


    


    
}