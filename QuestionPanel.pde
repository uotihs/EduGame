/*=========================================================================================
usage:
*
QuizUI quiz;


void setup()
{

    quiz = new QuizUI();

    quiz.ask(

      "you like NewTon?", "Yes", "Yesyes", "very Yes",
      "you like einstein?" , "yes","no","owo",
      "you like epstein?" ,"y","yy","yyy" ,

      choice -> {
        if (choice == 1) print("1");
        if (choice == 2) print("2");
        if (choice == 3) print("3");
      }

    );

}



// its a body-based method 
//(or lambda in java i forgot its technical term but it does not matters just mention)

void draw()
{


    quiz.display(color(100,150,50));  // the Color is for BackGroundColor!
    

}

*/


//=========================================================================================//



interface AnswerHandler {
  void onAnswer(int choice);
}

class QuizUI {
  Question[] current;
  AnswerHandler handler;

  public int aniTime = 0;
  public int chozenDiff = -1;
  public Button[] diffBut;
  public int wid = width;
  public int hei = height;

  void ask(
  String title, String a, String b, String c, 
  String title2, String a2, String b2, String c2, 
  String title3, String a3, String b3, String c3, 
  AnswerHandler onAnswer
  ) 
  {
    current = new Question[] 
    {
      new Question(title, a, b, c, width, height),
      new Question(title2, a2, b2, c2, width, height),
      new Question(title3, a3, b3, c3, width, height),
    };


    handler = onAnswer;
  }

  public QuizUI(){
    
    diffBut = new Button[]
    {
      new Button("簡單",this.wid/4,this.hei/10,wid/5,hei/8 ),
      new Button("中等",this.wid/4 + this.wid/5 + this.wid/20 ,this.hei/10,wid/5,hei/8 ),
      new Button("困難",this.wid/4 + 2*this.wid/5 + 2*this.wid/20,this.hei/10,wid/5,hei/8 )
    };

  }

  void displayDiffChoose()
  {
    pushMatrix();
    pushStyle();
    rectMode(CENTER);

    aniTime+=2;
    for(int i = 0 ; i < 3 ; i++)
    {
      if(aniTime <= wid/10)
        diffBut[i].centery = aniTime;

      noStroke();
      fill(107, 71, 30);
      rect( diffBut[i].centerx , 0 , 10 ,diffBut[i].centery);

      diffBut[i].printButton( 5 ,107, 71, 30, 138, 108, 76 , 25 , 0 , 0 , 0);

      if(diffBut[i].checkmouse())
        chozenDiff = i;
      

    }

    popMatrix();
    popStyle();

  }

  void display(color BackGroundColor) {
    
    if (current == null) return;

    if (chozenDiff == -1) 
    {
      displayDiffChoose();
      return;
    
    }




    current[chozenDiff].Draw(BackGroundColor);
    int choice = current[chozenDiff].DetectAns();

    if (choice <= 0) return;

    AnswerHandler finished = handler;
    current = null;
    handler = null;
    finished.onAnswer(choice);
    // to make it operate the choice "right after i answer it"
    // and the GC will delete the finished cuz its a local variable
    // in case anyone doesnt know
  }
}









public class Question
{
   public int centerX;
   public int centerY;
   public String questionText;
   public String answer1;
   public String answer2;
   public String answer3;
   int wid;
   int hei;
   public boolean ended = false;

   public int animationTimeCount;
   
   Button ans1;
   Button ans2;
   Button ans3;
  
   int butHei;
   boolean AnimationDone = false;
   


  public Question(String questionText,String answer1,String answer2,String answer3,int w,int h)
  {

    this.animationTimeCount = 0;
    this.questionText = questionText;
    this.answer1 = answer1;
    this.answer2 = answer2;
    this.answer3 = answer3;
    this.wid = w;
    this.hei = h;

    butHei = this.hei/2- this.hei/30;
    this.ans1 = new Button(answer1,this.wid/4,this.hei/2- this.hei/30,w/5,h/8 );
    this.ans2 = new Button(answer2,this.wid/4 + this.wid/5 + this.wid/20 ,this.hei/2- this.hei/30,w/5,h/8 );
    this.ans3 = new Button(answer3,this.wid/4 + 2*this.wid/5 + 2*this.wid/20,this.hei/2- this.hei/30,w/5,h/8 );

  }
  


  public void Draw(color BackGroundColor)
  {

    if(!AnimationDone)
    {
      int spreadSpeed = 20;
      int spreadSpeedV = 40;
      float rotationSpeed = 0.1;
      animationTimeCount++;

      pushStyle();
      pushMatrix();

        fill(255);
        noStroke();
        translate(wid/2,hei/2);
        rotate(rotationSpeed*animationTimeCount/2);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);

        rotate(PI/4);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);

        rotate(PI/4);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);

        rotate(PI/4);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);
        
        rotate(PI/4);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);
        
        rotate(PI/4);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);
        
        rotate(PI/4);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);
        
        rotate(PI/4);

        triangle(0-animationTimeCount*spreadSpeed/5, -50, 0+animationTimeCount*spreadSpeed/5, -50, 0, -50-animationTimeCount*spreadSpeedV);
        //rect(0,0,spreadSpeed*animationTimeCount,spreadSpeed*animationTimeCount);
      
        popMatrix();
        popStyle();


      if(animationTimeCount*spreadSpeed/5*3 > wid)
      {
        pushMatrix();
        pushStyle();

        translate(wid/2,hei/2);
        fill(BackGroundColor);
        noStroke();
        int newTimer = animationTimeCount*spreadSpeed/5*3 - wid;

        int newSpreadSpeed = 5;

        circle(0,0,newTimer*newSpreadSpeed);

        popMatrix();
        popStyle();


        if(newTimer * spreadSpeed/3 >= wid)
        {
          int newNewTimer = newTimer - wid/newSpreadSpeed;

          ans1.centery = 0+newNewTimer*2;
          ans2.centery = 0+newNewTimer*2;
          ans3.centery = 0+newNewTimer*2;
          
          this.ans1.printButton( 5 ,107, 71, 30, 138, 108, 76 , 25 , 0 , 0 , 0);
          this.ans2.printButton( 5 ,107, 71, 30, 138, 108, 76 , 25 , 0 , 0 , 0);
          this.ans3.printButton( 5 ,107, 71, 30, 138, 108, 76 , 25 , 0 , 0 , 0);

          if(hei - newNewTimer >= hei/4*3)
          {
            DrawTextRect(hei - newNewTimer);
          }


          if(newNewTimer*2 >= butHei)
          {
            AnimationDone = true;
          }

        }

      }

      


    }
    else
    {
      pushStyle();
      
      rectMode(CENTER);
      fill(BackGroundColor);
      rect(wid/2,hei/2,wid,hei);

      
      strokeWeight(5);
      stroke(147, 111, 70);
      
      fill(168, 138, 116);
      rect(this.wid/2,this.hei/2+this.hei/4,this.wid/4*3,this.hei/3);


      fill(0);
      textSize(35);
      textAlign(CENTER, CENTER);
      text(this.questionText,this.wid/2,this.hei/2+this.hei/7);

      
      this.ans1.printButton( 5 ,107, 71, 30, 138, 108, 76 , 25 , 0 , 0 , 0);
      this.ans2.printButton( 5 ,107, 71, 30, 138, 108, 76 , 25 , 0 , 0 , 0);
      this.ans3.printButton( 5 ,107, 71, 30, 138, 108, 76 , 25 , 0 , 0 , 0);

      
      popStyle();
    }


  }
  
  public int DetectAns()
  {
    if(this.ans1.checkmouse()) { this.ended = true; return 1;}
    if(this.ans2.checkmouse()) { this.ended = true; return 2;}
    if(this.ans3.checkmouse()) { this.ended = true; return 3;}
    
    if(!this.ended)
    return 0;
    else
    return -1;
  }

  public void DrawTextRect(int Hei)
  {
    pushStyle();
    
    rectMode(CENTER);
    strokeWeight(5);
    stroke(147, 111, 70);
      
    fill(168, 138, 116);
    rect(this.wid/2,Hei,this.wid/4*3,this.hei/3);


    fill(0);
    textSize(35);
    textAlign(CENTER, CENTER);
    text(this.questionText,this.wid/2,Hei-this.hei/4+this.hei/7);
    
    popStyle();
  }

  
}


