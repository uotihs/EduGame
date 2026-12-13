import java.util.Queue;
import java.util.LinkedList;
import java.util.Map;
import java.util.Collections;
import java.util.ArrayDeque;

public class Mob
{
  private float mobX=0, mobY=0, mobSize=0;
  private float speed=2;
  private int mobType=0, mobHealth=0, initMobHealth=0, randSeed=0;
  private int preRow=0, preColumn=0, stage=0, stageTimer=0,
    hitTimer=0, attackCooldown=0;
  private ArrayList<int[]> path = new ArrayList<>(),
    originalPath = new ArrayList<>();
  private boolean preCanSee = true;

  public Mob(MobData mobdata)
  {
    this.mobX = mobdata.getMobColumn() * gridSize;
    this.mobY = mobdata.getMobRow() * gridSize;
    this.initMobHealth = mobdata.getMobHealth();
    this.mobHealth = initMobHealth;
    this.mobSize = gridSize;
    this.randSeed = int(random(0, 24));
    this.mobType = (roomDisData[currentRow][currentColumn] / 10 - 1) * 2;
    updateRC();
    updatePath();
    MobSummonSound.Play();
  }

  public void move()
  {
    if(canSeePlayer())
    {
      preCanSee = true;
      float minDistance = gridSize * 2;
      float distance = dist(mobX, mobY, player.getPlayerX(), player.getPlayerY());
      attackPlayer(); 
      if(distance > minDistance) { chasePlayer(); }
    }
    else
    {
      if(preCanSee == true)
      {
        resetPath();
        preCanSee = false;
      }
      stage = 0;
      stageTimer = 0;
      walkTowardWaypoint();
    }
  }
  
  private boolean canSeePlayer()
  {
    return LoS(mobX, mobY, player.getPlayerX(), player.getPlayerY());
  }
  
  private boolean LoS(float startX, float startY, float endX, float endY)
  {
    float startCX = startX + gridSize / 2,
      startCY = startY + gridSize / 2,
      endCX = endX + gridSize / 2,
      endCY = endY + gridSize / 2;
      
    int currentColumn = (int)(startCX / gridSize),
      currentRow = (int)(startCY / gridSize),
      endColumn = (int)(endCX / gridSize),
      endRow = (int)(endCY / gridSize);
    if(currentRow == endRow && currentColumn == endColumn) { return true; }
    if(isObstacle(currentRow, currentColumn)) { return false; }
      
    float deltaX = endCX - startCX,
      deltaY = endCY - startCY;
      
    int stepRow, stepColumn;
    float nextXBoundary, nextYBoundary;
    if(deltaX > 0)
    { 
      stepColumn = 1;
      nextXBoundary = (currentColumn + 1) * gridSize;
    }
    else
    {
      stepColumn = -1;
      nextXBoundary = currentColumn * gridSize;
    }
    if(deltaY > 0)
    {
      stepRow = 1;
      nextYBoundary = (currentRow + 1) * gridSize;
    }
    else
    {
      stepRow = -1;
      nextYBoundary = currentRow * gridSize;
    }
    
    float tX, tY, tTotalX, tTotalY;
    if(deltaX != 0)
    {
      tX = abs(gridSize / deltaX);
      tTotalX = abs((nextXBoundary - startCX) / deltaX);
    }
    else
    {
      tX = Float.POSITIVE_INFINITY;
      tTotalX = Float.POSITIVE_INFINITY;
    }
    if(deltaY != 0)
    {
      tY = abs(gridSize / deltaY);
      tTotalY = abs((nextYBoundary - startCY) / deltaY);
    }
    else
    {
      tY = Float.POSITIVE_INFINITY;
      tTotalY = Float.POSITIVE_INFINITY;
    }
  
    while(currentRow != endRow || currentColumn != endColumn)
    {
      if(tTotalX < tTotalY)
      {
        currentColumn += stepColumn;
        tTotalX += tX;
      }
      else if(tTotalX > tTotalY)
      {
        currentRow += stepRow;
        tTotalY += tY;
      }
      else
      {
        if(isObstacle(currentRow + stepRow, currentColumn) ||
          isObstacle(currentRow, currentColumn + stepColumn))
        {
          return false;
        }
        currentRow += stepRow;
        currentColumn += stepColumn;
        tTotalX += tX;
        tTotalY += tY;
      }
      if(isObstacle(currentRow, currentColumn)) { return false; }
    }
    return true;
  }
  
  private void chasePlayer()
  {
    walkTowardTo(player.getPlayerX(), player.getPlayerY());
  }
  
  private void attackPlayer()
  {
    if(attackCooldown == 0)
    {
      if(stage == 0 && stageTimer == 0)
      {
         stageTimer = 10;
         stage = 1;
      }
      else if(stage == 1 && stageTimer == 0)
      {
        stage = 2;
        stageTimer = 6;
        bulletArr.add(
          new Bullet(mobX + mobSize / 2,  mobY + mobSize / 2, 
            player.playerX + player.getPlayerSize() / 2 - 15,
            player.playerY + player.getPlayerSize() / 2 - 15,
            10, 1, TargetType.PLAYER));
        MobAttackSound.Play();
        attackCooldown = 60;
      }
    }
    if(stage == 2 && stageTimer == 0)
    {
      stage = 0;
    }
  }
  
  private void walkTowardWaypoint()
  { 
    int[] curWaypoint = path.get(0);
    float thisWaypointX = (curWaypoint[1] + 1) * gridSize,
      thisWaypointY = (curWaypoint[0] + 1) * gridSize;
      
    float distanceToWaypoint = dist(thisWaypointX, thisWaypointY, mobX, mobY);
    if(distanceToWaypoint < speed)
    {  
      this.mobX = thisWaypointX;
      this.mobY = thisWaypointY;
      updatePath();
    }
    walkTowardTo(thisWaypointX, thisWaypointY);
  }
  
  private void walkTowardTo(float targetX, float targetY)
  {
    float deltaX = targetX - mobX, deltaY = targetY - mobY,
      distanceToTarget = dist(targetX, targetY, mobX, mobY);
    
    if(distanceToTarget == 0) { return; }
    
    float stepX = deltaX / distanceToTarget,
      stepY = deltaY / distanceToTarget;
      
    boolean verticalCollide = isVerticalCollided(stepY),
      horizontalCollide = isHorizontalCollided(stepX);
    
    if(verticalCollide && horizontalCollide)
    {
      //should not be happening, if so it's bad path finding.
      return;
    }
    else if(verticalCollide && !horizontalCollide)
    {
      if(Math.abs(deltaX) < speed)
      {
        this.mobX = targetX;
        updatePath();
      }
      else
      { this.mobX += speed * Math.signum(stepX); }
    }
    else if(!verticalCollide && horizontalCollide)
    {
      if(Math.abs(deltaY) < speed)
      {
        this.mobY = targetY;
        updatePath();
      }
      else
      { this.mobY += speed * Math.signum(stepY); } 
    }
    else
    {
      if(distanceToTarget < speed)
      {
        this.mobX = targetX;
        this.mobY = targetY;
        updatePath();
      }
      else
      {
        this.mobX += speed * (deltaX / distanceToTarget);
        this.mobY += speed * (deltaY / distanceToTarget);
      }
    }
    return;
  }
  
  private boolean isVerticalCollided(float stepY)
  {
    float nextY = mobY + stepY;
    int nextRow = 0;
    if(stepY < 0) { nextRow = (int)(nextY / gridSize); }
    else { nextRow = (int)((nextY + mobSize) / gridSize); }
    int leftColumn = (int)(mobX / gridSize),
      rightColumn = (int)((mobX + mobSize - 1) / gridSize);
    return isObstacle(nextRow, leftColumn) || isObstacle(nextRow, rightColumn);
  }
  
  private boolean isHorizontalCollided(float stepX)
  {
    float nextX = mobX + stepX;
    int nextColumn = 0;
    if(stepX < 0) { nextColumn = (int)(nextX / gridSize); }
    else { nextColumn = (int)((nextX + mobSize) / gridSize); }
    int topRow = (int)(mobY / gridSize),
      bottomRow = (int)((mobY + mobSize - 1) / gridSize);
    return isObstacle(topRow, nextColumn) || isObstacle(bottomRow, nextColumn);
  }

  private void updatePath()
  {
    if(path.size() <= 1) { resetPath(); }
    else { path.remove(0); }
  }
  
  private void resetPath()
  {
    ArrayList<int[]> newPath = getPath();
    if(path.size() <= 1 || !isSamePath(originalPath, newPath))
    {
      originalPath = newPath;
      path = newPath;
    }
  }
  
  private boolean isSamePath(ArrayList<int[]> originP, ArrayList<int[]> newP)
  {
    if(originP == null || newP == null) { return originP == newP; }
    if(originP.size() != newP.size()) { return false; }
    for(int i = 0; i < originP.size(); i++)
    {
      if(!Arrays.equals(originP.get(i), newP.get(i))) { return false; }
    }
    return true;
  }
  
  private ArrayList<int[]> getPath()
  {
    int endRow = max((int)((player.playerY + player.playerSize / 2) / gridSize) - 1, 0),
      endColumn = max((int)((player.playerX + player.playerSize / 2) / gridSize) - 1, 0);
     
    int startRow = max((int)((mobY + mobSize / 2) / gridSize) - 1, 0),
      startColumn = max((int)((mobX + mobSize / 2) / gridSize) - 1, 0);
      
    Queue<int[]> queue = new ArrayDeque<>();
    boolean[] visited = Arrays.copyOf(obsArr, obsArr.length);
    int[][] thisDirections = directions[randSeed];
    
    Map<Integer, Integer> parentMap = new HashMap<>();
    
    queue.add(new int[]{startRow, startColumn});
    parentMap.put(startRow * columns + startColumn, -1);
    visited[startRow * columns + startColumn] = true;
    
    while(!queue.isEmpty())
    {
      int[] cur = queue.poll();
      if(cur[0] == endRow && cur[1] == endColumn) { break; }
      
      for(int i = 0; i < 4; i++)
      {
        int nextRow = cur[0] + thisDirections[i][0],
          nextColumn = cur[1] + thisDirections[i][1];
        if(nextRow >= 0 && nextRow <= rows - 1
          && nextColumn >= 0 && nextColumn <= columns - 1)
        {
          if(!visited[nextRow * columns + nextColumn])
          {
            queue.add(new int[]{nextRow, nextColumn});
            parentMap.put(nextRow * columns + nextColumn, cur[0] * columns + cur[1]);
            visited[nextRow * columns + nextColumn] = true;
          }
        }
      }
    }
    ArrayList<int[]> path = new ArrayList<>();
    Integer cur = endRow * columns + endColumn;
    if(!parentMap.containsKey(cur)) { return path; }
    
    while(cur != null && cur != -1)
    {
      path.add(new int[]{cur / columns, cur % columns});
      cur = parentMap.get(cur);
    }
    Collections.reverse(path);
    return smoothPath(path);
  }
  
  private ArrayList<int[]> smoothPath(ArrayList<int[]> p)
  {
    if(p.size() <= 1) return p;

    ArrayList<int[]> smoothedPath = new ArrayList<>();
    smoothedPath.add(p.get(0));
    int curIndex = 0;
    
    while(curIndex < p.size() - 1)
    {
      int farthestIndex = curIndex + 1;
      
      for(int i = curIndex + 1; i < p.size(); i++)
      {
        float curX = p.get(curIndex)[1] * gridSize,
        curY = p.get(curIndex)[0] * gridSize,
        targetX = p.get(i)[1] * gridSize,
        targetY = p.get(i)[0] * gridSize;

        if(LoS(curX, curY, targetX, targetY)) { farthestIndex = i; }
        else { break; }
      }
      
      smoothedPath.add(p.get(farthestIndex));
      curIndex = farthestIndex;
    }
    return smoothedPath;
  }
  
  public boolean isInSameGrid()
  {
    int curRow = max((int)(mobY + gridSize / 2) - 1, 0),
      curColumn = max((int)(mobX + gridSize / 2) - 1, 0);
    return curRow == preRow && curColumn == preColumn;
  }
  public void updateRC()
  {
    preRow = max((int)((mobY + gridSize / 2) / gridSize) - 1, 0);
    preColumn = max((int)((mobX + gridSize / 2) / gridSize) - 1, 0);
  }

  public void renderMob()
  {
    image(mobImages[mobType * 3 + stage], mobX, mobY, mobSize, mobSize);
    if(hitTimer <= 4 && hitTimer > 0)
    {
      blendMode(SUBTRACT);
      tint(#0B8AA2);
      image(mobImages[mobType * 3 + stage], mobX, mobY, mobSize, mobSize);
      noTint();
      blendMode(BLEND);
    }
    noTint();
    displayHealthPointBar();
  }
  
  private void displayHealthPointBar()
  {
    fill(#58090A);
    if(hitTimer <= 4 && hitTimer > 0) { fill(#E8070B); }
    rect(mobX - 5, mobY - gridSize / 5 - 5,
      gridSize + 10, gridSize / 5);
    fill(#E8070B);
    if(hitTimer <= 4 && hitTimer > 0) { fill(#FFDBDC); }
    rect(mobX, mobY - gridSize / 5 - 1,
      gridSize * ((float)mobHealth / initMobHealth), gridSize / 10);
  }
  
  public boolean isDead() { return mobHealth <= 0; }
  
  public float getMobX() { return mobX; }
  public float getMobY() { return mobY; }
  public float getMobSize() { return mobSize; }
  public int getMobHealth() { return mobHealth; }
  public int getInitMobHealth() { return initMobHealth; }
  public int getPreRow() { return preRow; }
  public int getPreColumn() { return preColumn; }
  public int getHitTimer() { return hitTimer; }
  public boolean thisCanSeePlayer() { return canSeePlayer(); }
  
  public void setMobSpeed(int inputValue) { this.speed = inputValue; }
  public void addMobHealth(int inputValue)
  {
    this.mobHealth = min(max(mobHealth + inputValue, 0), initMobHealth);
    if(this.mobHealth == 0) MobDieSound.Play();
    particleHandler.addBleed(mobX + mobSize / 2, mobY + mobSize / 2);
  }
  public void addAttackCooldown(int inputValue)
  { 
    this.attackCooldown = max(attackCooldown + inputValue, 0);
  }
  public void gotHit() { hitTimer = 4; }
  public void updateHitTimer() { hitTimer = max(hitTimer - 1, 0); }
  public void updateStageTimer() { stageTimer = max(stageTimer - 1, 0); }
}

public class Boss
{
  private float bossX = 0, bossY = 0, bossSize = 0;
  private int bossType = 0, attackCooldown = 60,
    stage = 0, stageTimer = 0;
  private int narrowBurstLeft = 0, traceBulletsLeft = 0; 
  private float lockedTargetAngle = 0, bossDisplayHealth = 0;
  private boolean isCharging = false;
  
  public Boss()
  {
    teleportToLegMob();
    this.bossSize = gridSize;
    this.bossType = roomDisData[currentRow][currentColumn] / 10 - 1;
    this.bossDisplayHealth = legMob.getMobHealth();
    if(bossType == 2) { legMob.setMobSpeed(0); }
  }
  
  public void attack()
  {
    if(attackCooldown == 0)
    {
      if(stage == 0 && stageTimer == 0)
      {
         stageTimer = 10;
         stage = 1;
      }
      else if(stage == 1 && stageTimer == 0)
      {
        stage = 2;
        stageTimer = 6;
        if(bossType == 0) { physicsBossAttack(); }
        else if(bossType == 1) { mathBossAttack(); }
        else if(bossType == 2) { chemistryBossAttack(); }
        attackCooldown = 60;
      }
    }
    if(stageTimer == 0)
    {
      if(isCharging)
      {
        isCharging = false;
        legMob.setMobSpeed(2);
        narrowRangeAttack();
      }
      if(narrowBurstLeft > 0) { fireNarrowWave(); }
      if(traceBulletsLeft > 0) { fireTraceBullet(); }
      if(narrowBurstLeft + traceBulletsLeft != 0) { stageTimer = 3; }
      if(stage == 2 && narrowBurstLeft + traceBulletsLeft == 0)
      {
        stage = 0;
        stageTimer = 6;
      }
    }
  }
  
  private void physicsBossAttack()
  {
    int randNum = int(random(10));
    if(randNum < 2) { wideRangeAttack(); }
    else if(randNum < 5) { narrowRangeAttack(); }
    else if(randNum < 9) { traceBulletAttack(); }
    else { healing(); }
  }
  
  private void mathBossAttack()
  {
    int randNum = int(random(10));
    if(randNum < 7)
    {
      if(legMob.thisCanSeePlayer()) { chargeAttack(); }
      else { bounceBulletAttack(); }
    }
    else { traceBulletAttack(); }
  }
  
  private void chemistryBossAttack()
  {
    int randNum = int(random(10));
    if(randNum < 4)
    {
      if(mobArr.size() == 0) { summonMobs(); }
      else { narrowRangeAttack(); }
    }
    else if(randNum < 8) { wideRangeAttack(); }
    else { bounceBulletAttack(); }
  }
  
  private void wideRangeAttack()
  {
    int steps = 12;
    float centerBossX = bossX + bossSize / 2,
      centerBossY = bossY + bossSize / 2;
    for(int i = 0; i < steps; i++)
    {
      float angle = PI * 2.0 / steps * i;
      bulletArr.add(new Bullet(
        centerBossX, centerBossY,
        centerBossX + cos(angle), centerBossY + sin(angle),
        10, 1, TargetType.PLAYER)); 
    }
    shakeTimer = 10;
    GroundSlamSound.Play();
  }
  
  private void narrowRangeAttack()
  {
    lockedTargetAngle = atan2(player.getPlayerY() - bossY,
      player.getPlayerX() - bossX);
    narrowBurstLeft = 5;
    fireNarrowWave();
  }
  
  private void fireNarrowWave()
  {
    float spreadAngle = 0.5,
      centerBossX = bossX + bossSize / 2,
      centerBossY = bossY + bossSize / 2;
    for(int i = 0; i < 3; i++)
    {
      float thisAngle = lockedTargetAngle + spreadAngle * (i - 1);
      bulletArr.add(new Bullet(
        centerBossX, centerBossY,
        centerBossX + cos(thisAngle), centerBossY + sin(thisAngle),
        10, 1, TargetType.PLAYER));
    }
    narrowBurstLeft -= 1;
    MobAttackSound.Play();
  }
  
  private void bounceBulletAttack()
  {
    float angle = atan2(player.getPlayerY() - bossY,
      player.getPlayerX() - bossX),
      centerBossX = bossX + bossSize / 2,
      centerBossY = bossY + bossSize / 2;
    for(int i = 0; i < 3; i++)
    {
      float thisAngle = angle + 0.5 * (i - 1);
      bulletArr.add(new Bullet(
        centerBossX, centerBossY,
        centerBossX + cos(thisAngle), centerBossY + sin(thisAngle),
        10, 2, TargetType.PLAYER));
    }
    MobAttackSound.Play();
  }
  
  private void traceBulletAttack()
  {
    traceBulletsLeft = 15;
    fireTraceBullet();
  }
  
  private void fireTraceBullet()
  {
    float thisAngle = atan2(player.getPlayerY() - bossY,
      player.getPlayerX() - bossX),
      centerBossX = bossX + bossSize / 2,
      centerBossY = bossY + bossSize / 2;;
    bulletArr.add(new Bullet(
      centerBossX, centerBossY,
      centerBossX + cos(thisAngle), centerBossY + sin(thisAngle),
      10, 1, TargetType.PLAYER));
    traceBulletsLeft -= 1;
    MobAttackSound.Play();
  }
  
  private void summonMobs()
  {
    int steps = int(random(3)) + 1;
    for(int i = 0; i < steps; i++)
    {
      float thisAngle = (float)PI / steps * i;
      int mobRow = (int)((bossY + bossSize / 2 +
        sin(thisAngle) * gridSize * 0.75) / gridSize),
        mobColumn = (int)((bossX + bossSize / 2 +
        cos(thisAngle) * gridSize * 0.75) / gridSize);
      if(mobRow < 0 || mobRow > rows - 1 ||
          mobColumn < 0 || mobColumn > columns - 1) { return; }
      if(!isObstacle(mobRow, mobColumn))
      {
        Mob newMob = new Mob(new MobData(mobRow, mobColumn, 100));
        mobArr.add(newMob);
        mobGridArr[mobRow * columns + mobColumn].add(newMob);
      }
    }
  }
  
  private void chargeAttack()
  {
    isCharging = true;
    legMob.setMobSpeed(10);
    shakeTimer = 10;
    GroundSlamSound.Play();
  }
  
  private void healing()
  {
    legMob.addMobHealth(30); 
    bossDisplayHealth = legMob.getMobHealth();
    particleHandler.addHealing(bossX, bossY);
    particleHandler.addHealing(
        gridSize * 3 + gridSize * 5 * ((float)legMob.getMobHealth() / legMob.getInitMobHealth()),
        gridSize * (7.0 / 16) + gridSize / 8);
    HealingSound.Play();
  }
  
  public void teleportToLegMob()
  {
    this.bossX = legMob.getMobX();
    this.bossY = legMob.getMobY();
  }
  
  public void renderBoss()
  {
    image(mobImages[bossType * 6 + 3 + stage], bossX, bossY, bossSize, bossSize);
    if(legMob.getHitTimer() <= 4 && legMob.getHitTimer() > 0)
    {
      blendMode(SUBTRACT);
      tint(#0B8AA2);
      image(mobImages[bossType * 6 + 3 + stage], bossX, bossY, bossSize, bossSize);
      noTint();
      blendMode(BLEND);
    }
  }
  
  public void renderBossHealthBar()
  {
    updateDisplayHealth();
    
    float dy = abs(player.getPlayerY() - gridSize), alpha = 0;
    if(dy < gridSize * 2)
    {
      alpha = max(min(map(dy, 0, gridSize * 2, 70, 255), 255), 70);
      tint(255, alpha);
    }
    
    image(bossHealthBarFrame, gridSize * 2, 0,
      gridSize * 7, gridSize);
    
    /*
    fill(#E8070B);
    if(legMob.getHitTimer() <= 4 && legMob.getHitTimer() > 0) { fill(#FFDBDC); }
    rect(gridSize * 3, gridSize * (7.0 / 16),
      gridSize * 5 * ((float)legMob.getMobHealth() / legMob.getInitMobHealth()),
      gridSize / 8);
    */
    fill(#FFDBDC);
    rect(gridSize * 3, gridSize * (7.0 / 16),
      gridSize * 5 * (bossDisplayHealth / legMob.getInitMobHealth()),
      gridSize / 8);
    fill(#E8070B);
    rect(gridSize * 3, gridSize * (7.0 / 16),
      gridSize * 5 * ((float)legMob.getMobHealth() / legMob.getInitMobHealth()),
      gridSize / 8);
      
    if(legMob.getHitTimer() == 4)
    {
      particleHandler.addBleed(
        gridSize * 3 + gridSize * 5 * ((float)legMob.getMobHealth() / legMob.getInitMobHealth()),
        gridSize * (7.0 / 16) + gridSize / 8);
    }
    
    image(text[bossType], gridSize * 2, 0, gridSize * 3, gridSize);
    noTint();
  }
  
  private void updateDisplayHealth()
  {
    float deltaHealth = legMob.getMobHealth() - bossDisplayHealth;
    if(abs(deltaHealth) < 1)
    {
      bossDisplayHealth = legMob.getMobHealth();
      return;
    }
    bossDisplayHealth += deltaHealth * 0.1;
  }
  
  public void addAttackCooldown(int inputValue)
  { 
    this.attackCooldown = max(attackCooldown + inputValue, 0);
  }
  public void updateStageTimer() { stageTimer = max(stageTimer - 1, 0); }
}
