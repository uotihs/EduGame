/*

||====================================================================================================||


                                      **BUTTON**


//=======declare========//


Button but = Button(String word,int centerx,int centery,int width,int height);


//======in Draw()======//

1.    but.printButton();

2.    if(but.checkmouse() == true)
      {
            //the button is surely clicked!
      }

//====================//

Note :

1. you can surely access its position for flexible usages;
2. the width and height is fixed for easier maintainence
3. you can modify the text by easily add font before printButton();


||====================================================================================================||


                                      **SLIDERBAR**


//=======declare========//


SliderBar sbar = SliderBar(int centerx, int centery, int widthForSlide, int knotRadius);


//======in Draw()======//

1.    sbar.printSlider();

2.    sbar.nowValue(); //will return the value btw 0 & 100

//====================//

Note :

1. you can surely access its position for flexible usages;
2. the width and height is fixed for easier maintainence

*/


public class Button{
      public int centerx;
      public int centery;
      public boolean pressed = false;
      public boolean onit = false;
      public String word = null;
      int width1;
      int height1;
      public Button(String word,int centerx,int centery,int width1,int height1)
      {
        this.word = word;
        this.centerx = centerx;
        this.centery= centery;
        this.width1 = width1;
        this.height1 = height1;
      }
      public void printButton()
      {
        strokeWeight(3);
        fill(255);
        if(onit)fill(#D8D8D8);
        if(pressed)fill(#5D5C5C);
        rectMode(CENTER);
        rect(this.centerx,this.centery,this.width1,this.height1,20);
        
        if(word!=null)
        {
          textSize(30);
          textAlign(CENTER,CENTER);
          fill(#5D5C5C);
          text(word,centerx,centery);
        }
        
        
      }
      // public void printButton(int strokeW ,int sr,int sg,int sb,int br,int bg,int bb,int textS,int tr,int tg,int tb)
      // {

      //   strokeWeight(strokeW);
      //   stroke(sr,sg,sb);
      //   fill(br,bg,bb);
      //   if(onit && br>20 && bg>20 && bb>20) fill(br-20,bg-20,bb-20);
      //   else if(onit) fill(#D8D8D8);

      //   if(pressed&& br>70 && bg>70 && bb>70)fill(br-70,bg-70,bb-70);
      //   else if(pressed) fill(#5D5C5C);
        
      //   rectMode(CENTER);
      //   rect(this.centerx,this.centery,this.width1,this.height1);
        
      //   if(word!=null)
      //   {
      //     textSize(textS);
      //     textAlign(CENTER,CENTER);
      //     fill(tr,tg,tb);
      //     text(word,centerx,centery);
      //   }
        
        
      // }

      public void printButton(int strokeW ,int sr,int sg,int sb,int br,int bg,int bb,int textS,int tr,int tg,int tb)
      {
        strokeWeight(strokeW);
        stroke(sr,sg,sb);
        fill(br,bg,bb);
        if(onit) fill((br+sr) /2,(bg+sg)/2,(bb+sb)/2);
        else if(onit) fill(#D8D8D8);

        if(pressed && sr<255-20 && sg<255-20 && sb<255-20)fill(sr+20,sg+20,sb+20);
        else if(pressed) fill(#5D5C5C);
        
        rectMode(CENTER);
        rect(this.centerx,this.centery,this.width1,this.height1);
        
        if(word!=null)
        {
          textSize(textS);
          textAlign(CENTER,CENTER);
          fill(tr,tg,tb);
          text(word,centerx,centery);
        }
        
        
      }
      
      public void renderPauseButton()
      {
        //checkmouse()
        pushStyle();
        imageMode(CENTER);
        int thisImageIndex;
        
        if(pressed) { thisImageIndex = 2; }
        else if(onit) { thisImageIndex = 1; }
        else { thisImageIndex = 0; }
        
        if(player.getPlayerX() > width - gridSize * 2.5 
          && player.getPlayerY() < gridSize * 2.5)
        {
          float d = dist(player.getPlayerX(), player.getPlayerY(),
            width - gridSize, gridSize);
          float alpha = max(min(map(d, 0, gridSize * 2, 70, 255), 255), 70);
          tint(255, alpha);
        }
        
        image(pauseButtonImages[thisImageIndex], centerx, centery, width1, height1);
        noTint();
        popStyle();
      }
      
      public boolean checkmouse()
      {
        if(mouseX >= this.centerx - this.width1/2 && mouseX <= this.centerx + this.width1/2 && mouseY >= this.centery - this.height1/2 && mouseY <= this.centery + this.height1/2 )
        {
          if(mousePressed)
          {
            this.pressed = true;
          }
          
          if(!mousePressed && this.pressed)
          {
            this.pressed = false;
            ButtonSound.Play();
            return true;
          }
          this.onit = true;
        }
        else
        {
          this.pressed = false;
          this.onit = false;
        }
        
        if(!mousePressed)this.pressed = false;
        return false;
      }
      
  public void setButtonWord(String inputStr) { this.word = inputStr;} 
}


public class SliderBar 
{
  public int centerx;
  public int centery;
  public int value = 50;
  public boolean pressed = false;
  public boolean onit = false;

  int width1;
  int height1;
  boolean wasMousePressed = false;

  public SliderBar(int centerx, int centery, int width1, int height1) 
  {
    this.centerx = centerx;
    this.centery = centery;
    this.width1 = max(1, width1);
    this.height1 = max(1, height1);
  }

  public float nowValue() 
  {
    float left = centerx - this.width1 / 2.0f;
    float right = centerx + this.width1 / 2.0f;
    float radius = this.height1 / 2.0f;

    this.onit = ((mouseX >= left - radius) && (mouseX <= right + radius) && (mouseY >= centery - radius) && (mouseY <= centery + radius));

    if (mousePressed && !this.wasMousePressed) 
    {
      this.pressed = this.onit;
    }

    // boolean finished = pressed && !mousePressed;

    if (this.pressed) 
    {
      float x = constrain(mouseX, left, right);// if mouse < LEFT or mouse > RIGHT : mouse=> left,right
      value = round(map(x, left, right, 0, 100));//to map it into the value btw left,right
    }

    if (!mousePressed) this.pressed = false;
    this.wasMousePressed = mousePressed;
    return value;
  }

  public void printSlider() {
    float left = this.centerx - this.width1 / 2.0f;
    float right = this.centerx + this.width1 / 2.0f;
    float knobX = map(value, 0, 100, left, right);// this is the knot (ball on the slide)

    pushStyle(); // this func stores the outer style and do its

    strokeWeight(6);
    stroke(255);
    line(left, centery, right, centery);
    stroke(99 , 75 , 47);
    line(left, centery, knobX, centery);

    strokeWeight(5);
    stroke(99 , 75 , 47);
    fill(255);
    if (this.onit) fill(#D8D8D8);
    if (this.pressed) fill(99 +20, 75+20 , 47+20);
    rectMode(CENTER);
    rect(knobX, centery, this.height1, this.height1);

    popStyle();
  }
}



// SliderBar test;
// void setup()
// {
//  size(800,600);
//  test= new SliderBar(width/2,height/2,width/2,height/10);
  
  
// }


// void draw()
// {
  
//  test.printSlider();
 
 
//   println(test.nowValue());
 

// }
