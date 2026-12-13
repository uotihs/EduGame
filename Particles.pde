
public class Particles
{
  ArrayList<Particle> particleArr = new ArrayList<Particle> ();
  boolean isParticleEnable = true;
  
  public Particles() {}
  
  private class Particle
  {
    int existTimer = 0;
    private float particleX = 0, particleY = 0,
      stepX = 0, stepY = 0;
    ParticleType particleType = null;
    
    public Particle(float spawnX, float spawnY, float stepX, float stepY,
      int lastTime, ParticleType inputType)
    {
      this.particleX = spawnX;
      this.particleY = spawnY;
      this.stepX = stepX;
      this.stepY = stepY;
      this.existTimer = lastTime;
      this.particleType = inputType;
    }
    
    public void renderParticle()
    {
      pushStyle();
      rectMode(CENTER);
      if(particleType == ParticleType.BULLET_TRACE)
      {
        float size = (existTimer > 4) ? 8 : 4;
        fill(#FFEE58, map(existTimer, 0, 8, 0, 220));
        rect(particleX, particleY, size, size);
      }
      else if(particleType == ParticleType.BULLET_SPARK)
      {
        fill(#FAFF00, map(existTimer, 0, 12, 0, 255));
        rect(particleX, particleY, 8, 8);
      }
      else if(particleType == ParticleType.HEALING)
      {
        float alpha = max(min(map(existTimer, 0, 18, 0, 255), 255), 0);
        
        fill(#FFFFFF, alpha);
        rect(particleX, particleY, 20, 10);
        rect(particleX, particleY, 10, 20);

        fill(#57B732, alpha);
        rect(particleX, particleY, 16, 6);
        rect(particleX, particleY, 6, 16);
      }
      else if(particleType == ParticleType.BLEED)
      {
        fill(#C12121);
        rect(particleX, particleY, 10, 10);
      }
      else if(particleType == ParticleType.MOB_SUMMON)
      {
        if(existTimer > 12)
        {
          fill(#FFFFFF);
          rect(particleX, particleY, 16, 16);
        }
        else if(existTimer > 6)
        {
          fill(#D6D2D3);
          rect(particleX, particleY, 12, 12);
        }
        else
        {
          fill(#8E8A8B, map(existTimer, 0, 6, 0, 200));
          rect(particleX, particleY, 6, 6);
        }
      }
      else if(particleType == ParticleType.MOB_DIE)
      {
        if(existTimer > 12)
        {
          fill(#FF9E1B);
          rect(particleX, particleY, 12, 12);
        }
        else if(existTimer > 6)
        {
          fill(#D91E36);
          rect(particleX, particleY, 8, 8);
        }
        else
        {
          fill(#4A4446);
          rect(particleX, particleY, 4, 4);
        }
      }
      popStyle();
    }
    
    public void updateParticle()
    {
      particleX += stepX;
      particleY += stepY;
      existTimer = max(existTimer - 1, 0);
    }
    
    public boolean isDone() { return existTimer <= 0; }
  }
  
  public void addBulletTrace(float centerX, float centerY)
  {
    if(!isParticleEnable) { return; }
    particleArr.add(new Particle(centerX, centerY, 0, 0, 10, ParticleType.BULLET_TRACE));
  }
  
  public void addBulletSpark(float centerX, float centerY,
    float bulletStepX, float bulletStepY)
  {
    if(!isParticleEnable) { return; }
    float bounceAngle = atan2(-bulletStepY, -bulletStepX);
    
    for(int i = 0; i < 8; i++)
    {
      float angle = bounceAngle + random(-radians(55), radians(55)),
        speed = random(2.0, 5.5);
      int life = int(random(7, 13));
      
      particleArr.add(new Particle(centerX, centerY,
        cos(angle) * speed, sin(angle) * speed, life, ParticleType.BULLET_SPARK));
    }
  }
  
  public void addHealing(float centerX, float centerY)
  {
    if(!isParticleEnable) { return; }
    int count = 6;
    float angleStep = TWO_PI / count,
      startAngle = random(TWO_PI);

    for(int i = 0; i < count; i++)
    {
      float angle = startAngle + angleStep * i + random(-0.25, 0.25),
        dist = random(16, 28);

      float spawnX = centerX + cos(angle) * dist,
        spawnY = centerY + sin(angle) * dist;
        
      float stepX = cos(angle) * 0.4,
        stepY = random(-1.8, -1.0);

      particleArr.add(new Particle(spawnX, spawnY,
        stepX, stepY, 25, ParticleType.HEALING));
    }
  }
  
  public void addBleed(float centerX, float centerY)
  {
    if(!isParticleEnable) { return; }
    for(int i = 0; i < 4; i++)
    {
      float angle = random(TWO_PI), distance = 10 * sqrt(random(1));
      float spawnX = centerX + cos(angle) * distance,
        spawnY = centerY + sin(angle) * distance;

      float speed = random(1, 3);
      float stepX = cos(angle) * speed, stepY = sin(angle) * speed;

      particleArr.add(new Particle(spawnX, spawnY,
        stepX, stepY, 10, ParticleType.BLEED));
    }
  }
  
  public void addMobSummon(float centerX, float centerY)
  {
    if(!isParticleEnable) { return; }
    ring(centerX, centerY, 10, ParticleType.MOB_SUMMON);

    for(int i = 0; i < 14; i++)
    {
      float angle = random(TWO_PI),
        dist = 14 * sqrt(random(1));
      float spawnX = centerX + cos(angle) * dist,
        spawnY = centerY + sin(angle) * dist;

      float speed = random(0.3, 1.4);
      int life = int(random(12, 18));
      particleArr.add(new Particle(spawnX, spawnY,
        cos(angle) * speed, sin(angle) * speed - 0.4, life, ParticleType.MOB_SUMMON));
    }
  }
  
  public void addMobDie(float centerX, float centerY)
  {
    if(!isParticleEnable) { return; }
    ring(centerX, centerY, 12, ParticleType.MOB_DIE);

    for(int i = 0; i < 16; i++)
    {
      float angle = random(TWO_PI),
        dist = 10 * sqrt(random(1));
      float spawnX = centerX + cos(angle) * dist,
        spawnY = centerY + sin(angle) * dist;

      float speed = random(1.5, 5.0);
      int life = int(random(10, 20));
      particleArr.add(new Particle(spawnX, spawnY,
        cos(angle) * speed, sin(angle) * speed, life, ParticleType.MOB_DIE));
    }

    for(int i = 0; i < 12; i++)
    {
      float angle = random(TWO_PI),
        speed = random(4.5, 7.5);
      particleArr.add(new Particle(centerX, centerY,
        cos(angle) * speed, sin(angle) * speed,
        int(random(5, 9)), ParticleType.BULLET_SPARK));
    }
  }
 
  private void ring(float centerX, float centerY,
    float ringSize, ParticleType particleType)
  {
    int steps = 8;
    for(int i = 0; i < steps; i++)
    {
      float angle = (TWO_PI / steps) * i;
      float spawnX = centerX + cos(angle) * ringSize,
        spawnY = centerY + sin(angle) * ringSize;
    
      float speed = ringSize / 3.0,
        stepX = cos(angle) * speed, stepY = sin(angle) * speed;
        
      particleArr.add(new Particle(spawnX, spawnY,
        stepX, stepY, 10, particleType));
    }
  }
  
  public void move()
  {
    if(!isParticleEnable)
    {
      particleArr.clear();
      return; 
    }
    updateParticles();
    clearDoneParticles();
    renderParticles();
  }
  
  private void renderParticles()
  {
    for(Particle particle : particleArr)
    {
      particle.renderParticle(); 
    }
  }
  
  private void updateParticles()
  {
    for(Particle particle : particleArr)
    {
      particle.updateParticle(); 
    }
  }
  
  private void clearDoneParticles()
  {
    particleArr.removeIf(particle -> particle.isDone());
  }
  
  public boolean getIsParticleEnable() { return isParticleEnable; }
  
  public void clearParticles() { this.particleArr = new ArrayList<Particle> (); }
  public void flipIsParticleEnable() { this.isParticleEnable = !isParticleEnable; }
}
