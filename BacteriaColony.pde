/**
 * Bacteria Colony (Metaballs + Marching Squares)
 
 * Controls:
 *   SPACE  : toggle trails
 *   UP/DOWN: change blob count
 *   S      : save frame
 */

int W = 900, H = 900;

int cell = 8;              
int gw, gh;
float[][] field;

ArrayList<Blob> blobs = new ArrayList<Blob>();
int targetBlobs = 18;

float iso = 1.0;            
boolean trails = true;

void settings() {
  size(W, H, P2D);
  smooth(8);
}

void setup() {
  gw = W / cell + 1;
  gh = H / cell + 1;
  field = new float[gw][gh];

  for (int i = 0; i < targetBlobs; i++) {
    blobs.add(new Blob(random(width), random(height), random(24, 60)));
  }

  background(5);
}

void draw() {

  if (trails) {
    noStroke();
    fill(5, 12); 
    rect(0, 0, width, height);
  } else {
    background(5);
  }

  colonyBehavior();

  for (Blob b : blobs) {
    b.update();
  }

  computeField();

  stroke(255, 50);
  strokeWeight(4.0);
  drawContours();

  float t = frameCount * 0.01;
  colorMode(HSB, 360, 100, 100, 100);
  stroke((t * 40) % 360, 80, 100, 80);
  colorMode(RGB, 255, 255, 255, 255);
  strokeWeight(1.6);
  drawContours();

  drawNuclei();
}

void keyPressed() {
  if (key == ' ') {
    trails = !trails;
  }

  if (key == 's' || key == 'S') {
    saveFrame("bacteria-####.png");
  }

  if (keyCode == UP) {
    targetBlobs = min(60, targetBlobs + 2);
  }

  if (keyCode == DOWN) {
    targetBlobs = max(4, targetBlobs - 2);
  }

  while (blobs.size() < targetBlobs) {
    blobs.add(new Blob(random(width), random(height), random(24, 60)));
  }

  while (blobs.size() > targetBlobs) {
    blobs.remove(blobs.size() - 1);
  }
}

// ---------- Colony behavior ----------

void colonyBehavior() {
  float t = frameCount * 0.015;
  for (Blob b : blobs) {
    b.pulseTarget = 0.65 + 0.35 * noise(b.seed, t);
  }

  if (frameCount % 120 == 0 && blobs.size() < 60) {
    Blob parent = pickFatBlob();
    if (parent != null && parent.r > 34) {
      float childR = parent.r * random(0.35, 0.55);
      parent.r *= random(0.65, 0.78);

      Blob child = new Blob(parent.pos.x + random(-12, 12),
                            parent.pos.y + random(-12, 12),
                            childR);
     
      PVector dir = PVector.random2D().mult(random(1.5, 3.5));
      child.vel.add(dir);
      parent.vel.add(PVector.mult(dir, -1));

      child.seed = parent.seed + random(0.2, 2.0);

      blobs.add(child);
      targetBlobs = blobs.size();
    }
  }

  if (frameCount % 90 == 0 && blobs.size() > 6) {
    int tries = 20;
    while (tries-- > 0) {
      int i = int(random(blobs.size()));
      int j = int(random(blobs.size()));
      if (i == j) continue;
      Blob a = blobs.get(i);
      Blob b = blobs.get(j);

      float d = dist(a.pos.x, a.pos.y, b.pos.x, b.pos.y);
      if (d < (a.r + b.r) * 0.55) {
        float newR = sqrt(a.r*a.r + b.r*b.r);
        
        float wa = a.r*a.r, wb = b.r*b.r;
        PVector newPos = PVector.add(PVector.mult(a.pos, wa), PVector.mult(b.pos, wb)).div(wa + wb);
       
        PVector newVel = PVector.add(a.vel, b.vel).mult(0.5);

        Blob m = new Blob(newPos.x, newPos.y, newR);
        m.vel.set(newVel);
        m.seed = (a.seed + b.seed) * 0.5;

        blobs.remove(max(i, j));
        blobs.remove(min(i, j));
        blobs.add(m);

        targetBlobs = blobs.size();
        break;
      }
    }
  }

  if (blobs.size() != targetBlobs) {
    while (blobs.size() < targetBlobs) blobs.add(new Blob(random(width), random(height), random(24, 60)));
    while (blobs.size() > targetBlobs) blobs.remove(blobs.size() - 1);
  }
}

Blob pickFatBlob() {
  Blob best = null;
  float bestR = -1;
  for (Blob b : blobs) {
    if (b.r > bestR) { 
        bestR = b.r; best = b; 
    }
  }
  return best;
}

void computeField() {
  for (int x = 0; x < gw; x++) {
    for (int y = 0; y < gh; y++) field[x][y] = 0;
  }

  for (Blob b : blobs) {
    float bx = b.pos.x / cell;
    float by = b.pos.y / cell;
    float rr = (b.r * b.r) / (cell * cell);

    int minx = max(0, int(bx - b.r/cell - 3));
    int maxx = min(gw-1, int(bx + b.r/cell + 3));
    int miny = max(0, int(by - b.r/cell - 3));
    int maxy = min(gh-1, int(by + b.r/cell + 3));

    for (int x = minx; x <= maxx; x++) {
      for (int y = miny; y <= maxy; y++) {
        float dx = x - bx;
        float dy = y - by;
        float d2 = dx*dx + dy*dy + 0.0001;
        field[x][y] += rr / d2;
      }
    }
  }
}

void drawContours() {
 
  for (int x = 0; x < gw-1; x++) {
    for (int y = 0; y < gh-1; y++) {
      float a = field[x][y];       // top-left
      float b = field[x+1][y];     // top-right
      float c = field[x+1][y+1];   // bottom-right
      float d = field[x][y+1];     // bottom-left

      int state = 0;

      if (a > iso) {
        state |= 1;
      } 

      if (b > iso) {
        state |= 2;
      }

      if (c > iso) {
        state |= 4;
      } 

      if (d > iso) {
        state |= 8;
      }

      if (state == 0 || state == 15) {
        continue;
      }

      PVector e0 = interp(x, y, x+1, y, a, b);       
      PVector e1 = interp(x+1, y, x+1, y+1, b, c);  
      PVector e2 = interp(x, y+1, x+1, y+1, d, c);   
      PVector e3 = interp(x, y, x, y+1, a, d);       

      switch(state) {
        case 1:  
          lineV(e3, e0); 
          break;
        case 2:  
          lineV(e0, e1); 
          break;
        case 3:  
          lineV(e3, e1); 
          break;
        case 4:  
          lineV(e1, e2); 
          break;
        case 5:  
          lineV(e3, e0); lineV(e1, e2); 
          break; 
        case 6:  
          lineV(e0, e2); 
          break;
        case 7:  
          lineV(e3, e2); 
          break;
        case 8:  
          lineV(e2, e3); 
          break;
        case 9:  
          lineV(e0, e2); 
          break;
        case 10: 
          lineV(e0, e1); 
          lineV(e2, e3); 
          break; 
        case 11: 
          lineV(e1, e2); 
          break;
        case 12: 
          lineV(e1, e3); 
          break;
        case 13: 
          lineV(e0, e1); 
          break;
        case 14: 
          lineV(e0, e3); 
          break;
      }
    }
  }
}

PVector interp(int x1, int y1, int x2, int y2, float v1, float v2) {
  float t = (iso - v1) / (v2 - v1 + 0.00001);
  t = constrain(t, 0, 1);
  float px = lerp(x1, x2, t) * cell;
  float py = lerp(y1, y2, t) * cell;
  return new PVector(px, py);
}

void lineV(PVector p, PVector q) {
  line(p.x, p.y, q.x, q.y);
}

void drawNuclei() {
  noStroke();
  for (Blob b : blobs) {
    float t = frameCount * 0.02;
    float wob = noise(b.seed, t);
    float r = b.r * 0.12 * (0.7 + 0.6*wob);

    // nucleus glow
    fill(255, 18);
    ellipse(b.pos.x, b.pos.y, r*10, r*10);

    // nucleus core
    fill(255, 160);
    ellipse(b.pos.x, b.pos.y, r*2.2, r*2.2);
  }
}

// ---------- Blob class ----------

class Blob {
  PVector pos, vel;
  float r;
  float seed;
  float pulseTarget = 1.0;

  Blob(float x, float y, float rr) {
    pos = new PVector(x, y);
    vel = PVector.random2D().mult(random(0.8, 2.2));
    r = rr;
    seed = random(1000);
  }

  void update() {
    float t = frameCount * 0.01;

    PVector n = new PVector(
      noise(seed, t) - 0.5,
      noise(seed + 99.3, t) - 0.5
    ).mult(0.22);

    vel.add(n);
    vel.limit(3.2);

    pos.add(vel);

    if (pos.x < -40) {
      pos.x = width + 40;
    }

    if (pos.x > width + 40) {
      pos.x = -40;
    }

    if (pos.y < -40) {
      pos.y = height + 40;
    }

    if (pos.y > height + 40) {
      pos.y = -40;
    }

    float pul = 0.85 + 0.35 * sin(t*2.2 + seed*3.1);
    float desired = r * (0.75 + 0.55 * pulseTarget) * pul;
  
    float base = constrain(r, 18, 90);
    r = lerp(r, lerp(base, desired, 0.15), 0.06);
  }
}
