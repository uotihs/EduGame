
public class CutScene
{
  private class CutSceneCard
  {
    private String cardSpeaker = " ", cardText = " ";
    private int cardDuration = 0;
    public CutSceneCard(String inputSpeaker, String inputText, int inputDuration)
    {
      this.cardSpeaker = inputSpeaker;
      this.cardText = inputText;
      this.cardDuration = inputDuration;
    }
    public String getCardSpeaker() { return cardSpeaker; }
    public String getCardText() { return cardText; }
    public int getCardDuration() { return cardDuration; }
  }
  
  CutSceneType cutSceneType = null;
  int cutSceneTimer = 0, cardIndex = 0;
  boolean canContinue = false;
  
  CutSceneCard gameOverCard = new CutSceneCard("：Game Over", "挑戰失敗..."+
    "\n一覺醒來什麼都記不得了\n期末考哭哭", 60),
    winCard = new CutSceneCard("：You Won", "挑戰成功！"+
    "\n完全學會了夢境中的知識\n期末考拿了100分！", 60);
  CutSceneCard cards[] = {
    new CutSceneCard("可憐的學生","明天就要期末考了...\n怎麼不小心睡著了...", 60),
    new CutSceneCard("可憐的學生","恩？這裡是哪裡？", 30),
    new CutSceneCard("謎之音", "歡迎來到夢境世界\n挑戰者阿...", 60),
    new CutSceneCard("謎之音", "你必須透過\n回答寶箱中的問題強化自身\n利用知識的力量戰鬥", 80),
    new CutSceneCard("謎之音", "打敗數學、物理、化學\n三大區域的Boss\n"+
      "才能進到黃金的最終大門\n離開夢境世界", 80),
    new CutSceneCard("謎之音", "哈哈哈哈哈...\n詭異的反派笑聲（？", 30),
    new CutSceneCard("謎之音","咳）喔對了 以防你不知道\nWASD或方向鍵移動\n滑鼠控制射擊"+
      "\nR鍵可以換彈\nE鍵暫停喔", 80),
    new CutSceneCard("可憐的學生","這個怪人是誰啊？\n滑鼠是什麼啊？\n可以養嗎？", 60),
    new CutSceneCard("可憐的學生", "算了 想辦法打敗Boss\n逃離這個鬼地方吧！", 60)};
  
  public CutScene() {}
  
  public void renderCutScene()
  {
    if(cutSceneType != null)
    {
      if(cutSceneTimer == 0)
      {
        isPaused = true;
        if(cutSceneType == CutSceneType.FINAL_DOOR_DISPLAY) { cutSceneTimer = 60; }
        else if(cutSceneType == CutSceneType.BOSS_INTRO) { cutSceneTimer = 30; }
      }
      if(cutSceneType == CutSceneType.FINAL_DOOR_DISPLAY) { finalDoorDisplay(); }
      else if(cutSceneType == CutSceneType.BOSS_INTRO) { bossIntro(); }
      else if(cutSceneType == CutSceneType.GAME_INTRO) { gameIntro(); }
      else if(cutSceneType == CutSceneType.GAME_OVER) { gameOverCutScene(); }
      else if(cutSceneType == CutSceneType.WIN) { winCutScene(); }
    }
  }
  
  private void finalDoorDisplay()
  {
    float shakeIntensity = 0;
    if(cutSceneTimer >= 30 && cutSceneTimer <= 45)
    {
      shakeIntensity = map(cutSceneTimer, 45, 30, 0.2, 1.0);
    }
    else if(cutSceneTimer >= 15 && cutSceneTimer < 30)
    {
      shakeIntensity = pow(map(cutSceneTimer, 30, 15, 1.0, 0.0), 1.5);
    }
    
    float shakeMag = gridSize * 0.18 * shakeIntensity;
    float shakeX = random(-shakeMag, shakeMag);
    float shakeY = random(-shakeMag, shakeMag);

    float doorScale = 1.0;
    if (cutSceneTimer < 30 && cutSceneTimer > 20)
    {
      float popProgress = map(cutSceneTimer, 30, 20, 1, 0);
      doorScale = 1.0 + 0.15 * pow(popProgress, 2);
    }

    pushMatrix();
    translate(shakeX, shakeY);
    
    image(backgroundImage.get(474, 128, 474, 128),
      -10, -10, width + 20, gridSize * 3 + 20);
    image(backgroundImage.get(474, 0, 474, 384),
      -10, gridSize * 1.5 - 10, width + 20, height + gridSize / 3);
      
    pushMatrix();
    translate(width / 2, gridSize * 3);
    scale(doorScale);
    image(tiles[bossKilled + 11 + ((cutSceneTimer < 30)? 1 : 0)],
      -gridSize * 1.5, -gridSize * 1.5, gridSize * 3, gridSize * 3);
    popMatrix();
    
    popMatrix();
    
    if(cutSceneTimer >= 15 && cutSceneTimer <= 45)
    {
      pushMatrix();
      translate(width / 2, gridSize * 3);
      rotate(PI * cutSceneTimer / 30);
      fill(255, 242, 90, (15 - abs(30 - cutSceneTimer)) * 2 + 200);
      starShape(0, 0, (15 - abs(30 - cutSceneTimer)) * 20);
      popMatrix();
    }
    
    if (cutSceneTimer <= 30 && cutSceneTimer > 24)
    {
      float flashAlpha = 180 * pow(map(cutSceneTimer, 30, 24, 1, 0), 2);
      fill(255, 250, 210, flashAlpha);
      rect(0, 0, width, height);
    }
    renderMovieFrame();
  }
  
  private void bossIntro()
  {
    float barIn = min(1, max(0, map(cutSceneTimer, 30, 15, 0, 1)));
    float barInEased = 1 - pow(1 - barIn, 3);
    
    float barOut = min(1, max(0, map(cutSceneTimer, 6, 0, 0, 1)));
    float barOutEased = pow(barOut, 2);
    
    float barFactor = barInEased - barOutEased;
    float topOffset = lerp(-gridSize * 4, 0, barFactor);
    float bottomOffset = lerp(gridSize * 3.5, 0, barFactor);
    
    float reveal = min(1, max(0, map(cutSceneTimer, 30, 20, 0, 1)));
    float fadeOut = min(1, max(0, map(cutSceneTimer, 6, 0, 1, 0)));
    
    float brightness = lerp(0, 255, reveal);
    float alpha = lerp(0, 255, fadeOut);
    
    fill(#FFC1C2, 70 * fadeOut);
    rect(0, 0, width, height);
    
    pushMatrix();
    translate(0, topOffset);
    fill(#030303);
    rect(0, 0, width, gridSize * 3);
    triangle(0, gridSize * 3 - 1, width, gridSize * 3 - 1, 0, gridSize * 4);
    popMatrix();
    
    tint(brightness, alpha);
    float shakeProgress = min(1, max(0, map(cutSceneTimer, 20, 10, 1, 0)));
    float shakeMagnitude = gridSize * 0.25 * shakeProgress;
    float shakeX = random(-shakeMagnitude, shakeMagnitude);
    float shakeY = random(-shakeMagnitude, shakeMagnitude);
    
    pushMatrix();
    translate(gridSize * 4 + shakeX, gridSize * 5.7 + shakeY);
    rotate(-0.1);
    image(mobImages[(roomDisData[currentRow][currentColumn] / 10 - 1) * 6 + 3],
      -gridSize * 3, -gridSize * 3, gridSize * 3.7, gridSize * 3.7);
    popMatrix();
    
    pushMatrix();
    translate(0, bottomOffset);
    rect(0, height - gridSize * 2.5, width, gridSize * 2.5);
    triangle(0, height - gridSize * 2.5 + 1, width, height - gridSize * 2.5 + 1,
      width, height - gridSize * 3.5);
    popMatrix();
      
    image(wordCards[roomDisData[currentRow][currentColumn] / 10 - 1],
      gridSize * 5, gridSize * 5.5, gridSize * 6, gridSize * 2);
    noTint();
    
    if (cutSceneTimer <= 20 && cutSceneTimer > 12)
    {
      float flashProgress = map(cutSceneTimer, 20, 12, 1, 0);
      float flashAlpha = 220 * flashProgress;
      fill(255, 250, 210, flashAlpha);
      rect(0, 0, width, height);
    }
  }
  
  private void renderMovieFrame()
  {
    float barIn = min(1, max(0, map(cutSceneTimer, 60, 45, 0, 1)));
    float barInEased = 1 - pow(1 - barIn, 3);
    
    float barOut = min(1, max(0, map(cutSceneTimer, 15, 0, 0, 1)));
    float barOutEased = pow(barOut, 2);
    
    float factor = barInEased - barOutEased;
    
    float topOffset = lerp(-gridSize * 1.5, 0, factor);
    float bottomOffset = lerp(gridSize * 1.5, 0, factor);
    
    fill(#F5A039, 30 * factor);
    rect(0, 0, width, height);
    
    fill(#000000);
    rect(0, topOffset, width, gridSize * 1.5);
    rect(0, height - gridSize * 1.5 + bottomOffset, width, gridSize * 1.5);
  }
  
  private void gameIntro()
  {
    if(cardIndex == cards.length - 1 && cutSceneTimer == 0 && canContinue)
    {
      cardIndex = 0;
      isPaused = false;
      cutSceneType = null;
      canContinue = false;
      return;
    }
    if(cutSceneTimer == 0 && canContinue)
    {
      cardIndex += 1;
      canContinue = false;
      cutSceneTimer = cards[cardIndex].getCardDuration();
    }
    fill(#000000);
    rect(0, 0, width, height);
    typewriter(cards[cardIndex]);
  }
  
  private void gameOverCutScene()
  {
    if(cutSceneTimer == 0 && canContinue)
    {
      isPaused = false;
      cutSceneType = null;
      canContinue = false;
      startPanel.setNowPage(0);
      return;
    }
    fill(#000000);
    rect(0, 0, width, height);
    typewriter(gameOverCard);
  }
  
  private void winCutScene()
  {
    if(cutSceneTimer == 0 && canContinue)
    {
      isPaused = false;
      cutSceneType = null;
      canContinue = false;
      startPanel.setNowPage(0);
      return;
    }
    fill(#000000);
    rect(0, 0, width, height);
    
    float g1[] = updateGraph(frameCount * 0.015),
      g2[] = updateGraph(frameCount * 0.026);
    
    pushStyle();
    imageMode(CENTER);
    
    pushMatrix();
    translate(g1[0], g1[1]);
    rotate(g1[2]);
    image(playerImage, 0, 0, gridSize * 2, gridSize * 2);
    popMatrix();
    
    pushMatrix();
    
    translate(g2[0], g2[1]);
    rotate(g2[2]);
    image(mobImages[3], 0, 0, gridSize * 2, gridSize * 2);
    popMatrix();
    popStyle();
    
    typewriter(winCard);
  }
  
  private float[] updateGraph(float t)
  {
    return new float[] {map(sin(t * 1.1) + sin(t * 0.43), -2, 2, 0, width),
      map(cos(t * 0.8) + sin(t * 0.37), -2, 2, 0, height),
      (t * 0.5 + sin(t * 0.3)) % TWO_PI};
  }
  
  private void typewriter(CutSceneCard thisCard)
  {
    pushMatrix();
    translate(width / 2.0, height / 2.0);
    textFont(mandarinFont);
    textSize(50);
    fill(255);
  
    String fullText = thisCard.getCardText();
    String[] lines = split(fullText, "\n");
  
    float maxWidth = 0;
    for(String line : lines)
    {
      float w = textWidth(line);
      if (w > maxWidth) {  maxWidth = w; }
    }
  
    float anchorY = max(250, height * 0.35); 
  
    textAlign(CENTER, CENTER);
    String thisSpeaker = thisCard.getCardSpeaker();
    if(thisSpeaker != "") { text(thisSpeaker + "：", 0, -anchorY); }

    float lineSpacing = 75;
    float textStartY = -((lines.length - 1) / 2.0) * lineSpacing;

    float progress = 1.0 - ((float)cutSceneTimer / thisCard.getCardDuration());
    int nowLength = (int)(constrain(progress, 0, 1) * fullText.length());
    String[] visibleLines = split(fullText.substring(0, nowLength), "\n");

    textAlign(LEFT, CENTER);
    for (int i = 0; i < visibleLines.length; i++)
    {
      float lineY = textStartY + i * lineSpacing;
      text(visibleLines[i], -maxWidth / 2.0, lineY);
    }

    if(cutSceneTimer == 0)
    {
      float wave = sin(frameCount * 0.08);
      float floatY = wave * 5;
      textAlign(CENTER, CENTER);
      textSize(32);
      fill(255);
      text("[ SPACE \uEA88 ]", 0, anchorY + floatY);
    }
    popMatrix();
  }
  
  public CutSceneType getCutSceneType() { return cutSceneType; }
  
  public void setCutSceneTimer(int inputValue) { this.cutSceneTimer = inputValue; }
  public void setCutSceneType(CutSceneType inputType) { this.cutSceneType = inputType; }
  public void skipOrContinue()
  {
    if(cutSceneType == CutSceneType.FINAL_DOOR_DISPLAY
      || cutSceneType == CutSceneType.BOSS_INTRO || cutSceneType == null) { return; }
    if(cutSceneTimer != 0) { cutSceneTimer = 0; }
    else { canContinue = true; }
  }
  public void updateCutSceneTimer()
  {
    this.cutSceneTimer = max(cutSceneTimer - 1, 0);
    if(cutSceneTimer == 0 && (cutSceneType == CutSceneType.BOSS_INTRO
      || cutSceneType == CutSceneType.FINAL_DOOR_DISPLAY))
    {
      isPaused = false;
      cutSceneType = null;
    }
  }
}
