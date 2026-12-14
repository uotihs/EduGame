class StartPanel
{
    public int wid;
    public int hei;
    public Button startB;
    public Button creditB;
    public Button backCreditB;
    public PImage backGround;
    public int nowPage = 0;
    // 0 means startPanel
    // 1 means start
    // 2 means credit


    public StartPanel(int w,int h)
    {
        this.wid = w;
        this.hei = h;

        //============================//
        //                            //
        backGround = loadImage("images/startPanelBackground.png");//
        //                            //
        //============================//

        startB = new Button("開始遊戲",wid * 6 / 7 - 2,hei/3 - hei/7 + 5,wid/4,hei/10);
        creditB = new Button("分工表",wid * 6 / 7 - 2,hei/2 - hei/6 - 10,wid/4,hei/10);
        backCreditB = new Button("||",wid - wid/10 , hei/10 + 10 ,wid/10,hei/10);
    }

    public void draw()
    {        
        pushMatrix();
        translate(0,0);
        
        if(nowPage == 0) // start panel
        {
            //============================//
            //                            //
            image(backGround,0,0, wid, hei); //
            //                            //
            //============================//
            
            textFont(mandarinFont);
            textSize(60);
            /*fill(#4B692F);
            noStroke();
            rect(gridSize * 4, gridSize * 0.23, gridSize * 8, gridSize * 1.15, 20);*/
            String title = "退選學生的獨語";
            fill(#3D521C);
            noStroke();
            rectMode(CENTER);
            rect(gridSize * 8.3 + 1, gridSize * 0.75 + 1, 
              textWidth(title) + 5, g.textLeading + 2);
            fill(#85c526);
            text(title, gridSize * 8.3 + 3, gridSize * 0.75);
            
            startB.printButton(10, 99 , 75 , 47 , 153 ,126, 95, 40, 99 , 75 , 47);
            creditB.printButton(10, 99 , 75 , 47 , 153 ,126, 95, 40 ,99 , 75 , 47);

            nowPage = checkButton();
        }
        else if(nowPage == 1) {}
        else if(nowPage == 2) // credit
        {
            noStroke();
            fill(#3D521C);
            rectMode(CENTER);
            rect(width/2,height/2,width,height);

            if(backCreditB.checkmouse()) nowPage = 0;
            backCreditB.printButton(10, 99 , 75 , 47 , 153,
              126, 95, 40 ,99 , 75 , 47);
            
            fill(#85c526);
            pushStyle();
            textSize(45);
            textAlign(LEFT, TOP);
            text("分工表：\n"+
              "1.吳文禾：遊戲主要框架、檔案讀存\n"+
              "  角色與敵人行為和渲染、地圖與互動機制\n"+
              "  技能與特效系統、Aseprite美術素材設計\n"+
              "2.郭峻愷：音樂音效播放、題目動畫與系統\n"+
              "  UI元件與各介面、Git教學與協作支援\n"+
              "3.薛宇峻：遊戲測試、題目設計、簡報製作\n"+
              "  進度管理、內容發想\n"+
              "4.林宥廷：遊戲測試、題目設計、簡報製作\n"+
              "  進度管理、內容發想\n"+
              "5.黃暐宸：武器程式設計、遊戲測試\n  除錯測試\n"+
              "6.黃上銘：音樂音效製作", gridSize * 0.4, gridSize * 0.7);
            popStyle();
        }
        rectMode(CORNER);
        popMatrix();
    }

    public int checkButton()
    {
        if(startB.checkmouse()) { startNewGame(); return 1; }
        if(creditB.checkmouse()) return 2;
        return 0;
    }
    
    public void setNowPage(int inputValue) { this.nowPage = inputValue; }
}

class basicScenePauseUI
{
  public int wid;
  public int hei;

  public float MusicSoundValue=50;
  public float EffectSoundValue=50;

  public SliderBar musicSoundBar;
  public SliderBar effectSoundBar;
  public Button particleButton;
  public Button shakeButton;

  public basicScenePauseUI(int wid,int hei)
  {
    this.wid = wid;
    this.hei = hei;
    musicSoundBar = new SliderBar(wid / 2 + wid / 18 ,
      hei / 2 - hei / 6 - hei / 12 , wid / 2, hei / 24);
    effectSoundBar = new SliderBar(wid / 2 + wid / 18 ,
      hei / 2 - hei / 6 - hei / 12 + hei / 12 ,wid / 2,hei / 24);
    
    particleButton = new Button("粒子：開啟",wid/3-wid/15+10,hei/2-hei/15,wid/8+50,hei/12);
    shakeButton = new Button("震動：開啟",wid/3+wid/7+10,hei/2-hei/15,wid/8+50,hei/12);
  }

  public void printUI()
  {
    pushStyle();
    if(isPaused && cutScene.getCutSceneType() == null)
    {
      strokeWeight(8);
      stroke(99 , 75 , 47);
      rectMode(CENTER);
      fill( 153 ,126, 95);
      rect(wid/2,hei/2,wid/1.5,hei/1.5);
      // textAlign(CENTER, CENTER);
      fill(89 , 65 , 37);
      // text("testing pause panel",wid/2,hei/2);

      textSize(30);
      if(musicSoundBar != null)
      {
        text("音樂音量",wid/2 + wid/18 - wid/4 -60-5 , hei/2 - hei/6 - hei/12 );
        musicSoundBar.printSlider();
        MusicSoundValue = musicSoundBar.nowValue();

        // assign the value to the music player 
        Music.MusicVolumeChange(MusicSoundValue/100.0f);
      }
      if(effectSoundBar != null)
      {
        text("音效音量",wid/2 + wid/18 - wid/4 -60-5 ,
          hei/2 - hei/6 - hei/12 + hei/12 );
        effectSoundBar.printSlider();
        EffectSoundValue = effectSoundBar.nowValue();

        // assign the value to the music player 
        //print(EffectSoundValue);
        Music.EffectVolumeChange(EffectSoundValue/100.0f);
      }
      
      if(particleButton.checkmouse())
      {
        particleHandler.flipIsParticleEnable();
        particleButton.setButtonWord(particleHandler.getIsParticleEnable()?
          "粒子：開啟" : "粒子：關閉");
      }
      particleButton.printButton(5, 99 , 75 , 47 ,255 , 255 , 255, 20 ,99 , 75 , 47);
      
      if(shakeButton.checkmouse())
      {
        isShakeEnable = !isShakeEnable;
        shakeButton.setButtonWord(isShakeEnable? "震動：開啟" : "震動：關閉");
      }
      shakeButton.printButton(5, 99 , 75 , 47 ,255 , 255 , 255, 20 ,99 , 75 , 47);
    }
    popStyle();
  }
}

class basicSceneUI
{
  public Button pauseButton;
  public basicScenePauseUI pauseUI;
  public int wid;
  public int hei;
  public float musicSoundval = 50;
  public float effectSoundVal = 50;

  public basicSceneUI(int wid,int hei,basicScenePauseUI pauseUI)
  {
      this.wid = wid;
      this.hei = hei;
      this.pauseUI = pauseUI;
      pauseButton = new Button("ll",wid - hei/16 - 10 , hei/16 + 10 ,hei/8,hei/8);
  }

  public void printUI()
  {
    if(pauseButton.checkmouse()) { isPaused = !isPaused; }
        
    pauseButton.renderPauseButton();
    printMinimap();
    this.pauseUI.printUI();
    
    UpdateValues();
    rectMode(CORNER);
  }
  
  public void UpdateValues()
  {
    musicSoundval = this.pauseUI.MusicSoundValue;
    effectSoundVal = this.pauseUI.EffectSoundValue;
  }

  public void printMinimap()
  {
    if(player.getPlayerX() < gridSize * 2.5 
      && player.getPlayerY() < gridSize * 2.5)
    {
      float d = dist(player.getPlayerX(), player.getPlayerY(),
        gridSize, gridSize);
      float alpha = max(min(map(d, 0, gridSize * 2, 70, 255), 255), 70);
      tint(255, alpha);
    }
    // 31 25
    imageMode(CORNER);
    image(miniMapImage, 10, 10, 155, 125);
       
    fill(#58D130);
    rect(15 + currentColumn * 30, 15 + (currentRow - 1) * 30, 25, 25);
    noTint();
  }
}
