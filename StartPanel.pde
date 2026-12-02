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

        startB = new Button("開始遊戲",wid * 6 / 7,hei/3 - hei/7 + 5,wid/4,hei/10);
        creditB = new Button("分工表",wid * 6 / 7,hei/2 - hei/6 - 10,wid/4,hei/10);
        backCreditB = new Button("ll",wid - wid/10 , hei/10 + 10 ,wid/10,hei/10);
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
            fill(#618919);
            noStroke();
            rectMode(CENTER);
            rect(gridSize * 8.3 + 1, gridSize * 0.75 + 1, 
              textWidth(title) + 5, g.textLeading + 2);
            fill(#2B3C0C);
            text(title, gridSize * 8.3 + 3, gridSize * 0.75);
            
            startB.printButton(10, 99 , 75 , 47 , 153 ,126, 95, 40, 99 , 75 , 47);
            creditB.printButton(10, 99 , 75 , 47 , 153 ,126, 95, 40 ,99 , 75 , 47);

            nowPage = checkButton();
        }
        else if(nowPage == 1) {}
        else if(nowPage == 2) // credit
        {
            noStroke();
            fill(105,192,97);
            rectMode(CENTER);
            rect(width/2,height/2,width,height);

            if(backCreditB.checkmouse()) nowPage = 0;
            backCreditB.printButton(10, 99 , 75 , 47 , 153 ,126, 95, 40 ,99 , 75 , 47);
            
            fill(99 , 75 , 47 );
            textSize(50);
            text("credit\n 1. 吳文禾\n 2. 黃上銘\n 3. 薛宇峻\n 4. 郭峻愷\n 5. 林宥廷\n6. 黃暐宸",wid/5,hei/3+100);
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
