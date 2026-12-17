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
  : (declaration';')* instruction* EOF {System.out.printf(code_mvap);System.out.println("HALT");}
  ;

instruction
  : (affectation | expr) ';'
  | condition | boucle | block
  ;

block
  :  '{' {int adresseAvant = adresse; pilePortee.push(new HashMap<>());} (declaration';')* instruction* '}' {for(int i=0;i<pilePortee.peek().size();i++)code_mvap+="POP\n"; pilePortee.pop(); adresse=adresseAvant;}
  ;

expr
  : expr_int | expr_bool
  | ID '(' (INT|BOOL|ID) ',' (INT|BOOL|ID) ')'
  ;

expr_int 
  : expr_int '*' expr_int {code_mvap+= "MUL\n";}
  | expr_int '/' expr_int {code_mvap+= "DIV\n";}
  | expr_int '+' expr_int {code_mvap+= "ADD\n";}
  | '-' expr_int              {code_mvap+= "PUSHI -1\n MUL\n";}
  | expr_int '-' expr_int {code_mvap+= "SUB\n";}
  | '(' expr_int ')'
  | INT {code_mvap+= "PUSHI %s\n".formatted($INT.text);}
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
  | 'print(' expr_int ')' {code_mvap+= "WRITE\nPOP\n";}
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
  : ID '=' expr_int 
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
  : '{' (declaration';')* instruction* ('return' |'return'ID)? '}'
  ;

fonction 
  : {code_mvap+="LABEL %s\n".formatted($name.text)} 'int' name=ID '(' 'int' i1=ID ',' 'int' i2=ID ')' block_function
  ;
  
INT : ('0'..'9')+;
BOOL : 'true' | 'false';
ID : (('A'..'Z'|'a'..'z')+ ('0'..'9')*)+;

WS : (' '|'\t')+ -> skip;
NEWLINE : [\r\n] -> skip;
