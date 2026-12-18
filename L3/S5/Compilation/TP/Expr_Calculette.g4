grammar Expr_Calculette;

@header{
  import java.util.HashMap;
  import java.util.ArrayDeque;
}

@members{

  static class InfoSymbole{
    public final String type;
    public final String id;
    public final int adresse;
    public final boolean isLocal;
    
    public InfoSymbole(String type,String id,int adresse,boolean isLocal){
      this.type=type;
      this.id=id;
      this.adresse=adresse;
      this.isLocal=isLocal;
    }
  }

  String code_mvap= "";
  ArrayDeque<HashMap<String, InfoSymbole>> pilePortee = new ArrayDeque<>();
  int adresse = 0;
  {
  pilePortee.push(new HashMap<String, InfoSymbole>());
  }
}

programme 
  :{code_mvap+="JUMP MAIN\n";}fonction* {code_mvap+="LABEL MAIN\n";}(declaration';')* instruction* EOF {System.out.printf(code_mvap);System.out.println("HALT");}
  ;

instruction
  : (affectation | expr) ';'
  | condition | boucle | block
  | 'print(' expr ')' ';' {code_mvap+= "WRITE\nPOP\n";}
  | 'return' expr ';' { code_mvap += "STOREL -5\n"; }
  | 'return' ';'
  ;

block
  :  '{' {int adresseAvant = adresse; pilePortee.push(new HashMap<>());} (declaration';')* instruction* '}' {for(int i=0;i<pilePortee.peek().size();i++)code_mvap+="POP\n"; pilePortee.pop(); adresse=adresseAvant;}
  ;

expr
  : expr_int | expr_bool
  | appel_fonction
  ;

expr_int 
  : expr_int '*' expr_int {code_mvap+= "MUL\n";}
  | expr_int '/' expr_int {code_mvap+= "DIV\n";}
  | expr_int '+' expr_int {code_mvap+= "ADD\n";}
  | '-' expr_int              {code_mvap+= "PUSHI -1\n MUL\n";}
  | expr_int '-' expr_int {code_mvap+= "SUB\n";}
  | '(' expr_int ')'
  | INT {code_mvap+= "PUSHI %s\n".formatted($INT.text);}
  | appel_fonction
  | ID   
    {
      for (HashMap<String, InfoSymbole> portee : pilePortee){
        if (portee.containsKey($ID.text)){
          if(portee.get($ID.text).isLocal) code_mvap+= "PUSHL %s\n".formatted(portee.get($ID.text).adresse);
          else code_mvap+= "PUSHG %s\n".formatted(portee.get($ID.text).adresse);
          break;
        }
      }
    }
  ;

expr_bool 
  : expr_int '=='expr_int {code_mvap+="EQUAL\n";}
  | expr_int '<='expr_int {code_mvap+="INFEQ\n";}
  | expr_int '>='expr_int {code_mvap+="SUPEQ\n";}
  | expr_int '<>'expr_int {code_mvap+="NEQ\n";}
  | expr_int '<' expr_int {code_mvap+="INF\n";}
  | expr_int '>' expr_int {code_mvap+="SUP\n";}

  | 'not' expr_bool {code_mvap+="PUSHI 0\nEQUAL\n";}
  | expr_bool 'and' expr_bool  {code_mvap+="MUL\n";}
  | expr_bool 'or' expr_bool {code_mvap+="ADD\nPUSHI 0\nSUP\n";}
  | '(' expr_bool ')' {}
  | BOOL {code_mvap+= "PUSHI %s\n".formatted($BOOL.text.equals("true")? "1" : "0");}
  ;

declaration
  : 'int' ID 
  {
    pilePortee.peek().put($ID.text,new InfoSymbole("INT",$ID.text,adresse++,pilePortee.size()>1));
    code_mvap+= "PUSHI 0\n";
  } 
  (',' i=ID 
    {
      pilePortee.peek().put($i.text,new InfoSymbole("INT",$i.text,adresse++,pilePortee.size()>1));
      code_mvap+= "PUSHI 0\n";
    }
  )* 
  ;

affectation
  : ID '=' expr 
  {
    for (HashMap<String, InfoSymbole> portee : pilePortee){
      if (portee.containsKey($ID.text)){
        if(portee.get($ID.text).isLocal)code_mvap+= "STOREL %s\n".formatted(portee.get($ID.text).adresse);
        else code_mvap+= "STOREG %s\n".formatted(portee.get($ID.text).adresse);
        break;
      }
    }
  }
  ;


condition
  : expr_bool '?' {code_mvap+="JUMPF X\n";}  block ':' {code_mvap+="JUMP Y\nLABEL X\n";} block ';' {code_mvap+="LABEL Y\n";}
  | 'if' '('expr_bool ')' {code_mvap+="JUMPF X\n";} block {code_mvap+="JUMP Y\nLABEL X\n";} 'else' block {code_mvap+="LABEL Y\n";}
  ;

boucle
  : 'for' '('affectation ';'{code_mvap+="LABEL DEBUT\n";} expr_bool {code_mvap+="JUMPF END\nJUMP CODE\n";}';' {code_mvap+="LABEL AFF\n";} affectation {code_mvap+="JUMP DEBUT\n";}')' {code_mvap+="LABEL CODE\n";} block {code_mvap+="JUMP AFF\nLABEL END\n";}
  | 'while' '(' {code_mvap+="LABEL DEBUT\n";} expr_bool {code_mvap+="PUSHI 0\nEQUAL\nJUMPF END\n";} ';' ')' block {code_mvap+="JUMP DEBUT\nLABEL END\n";}
  ;

block_function
  : '{' (declaration';')* instruction* '}'
  ;

appel_fonction
  : {code_mvap+="PUSHI 0\n";} ID '(' expr ',' expr ')' {code_mvap+="CALL %s\nPOP\nPOP\n".formatted($ID.text);}
  ;

fonction 
  : 'int' name=ID '(' 'int' i1=ID ',' 'int' i2=ID ')' 
  {
    code_mvap+="LABEL %s\n".formatted($name.text);
    int adresseAvant=adresse;
    adresse=0;
    pilePortee.push(new HashMap<>());
    pilePortee.peek().put($i1.text,new InfoSymbole("INT",$i1.text,adresse,true));code_mvap+="PUSHI 0\n";
    code_mvap+="PUSHL -4\nSTOREL %s\n".formatted(adresse++);
    pilePortee.peek().put($i2.text,new InfoSymbole("INT",$i2.text,adresse,true));code_mvap+="PUSHI 0\n";
    code_mvap+="PUSHL -3\nSTOREL %s\n".formatted(adresse++);
  } 
  block_function
  {
    code_mvap+="RETURN\n";
    pilePortee.pop();
    adresse=adresseAvant;
  }
  ;
  
INT : ('0'..'9')+;
BOOL : 'true' | 'false';
ID : (('A'..'Z'|'a'..'z')+ ('0'..'9')*)+;

WS : (' '|'\t')+ -> skip;
NEWLINE : [\r\n] -> skip;
