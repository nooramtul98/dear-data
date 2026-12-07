// My 100 Moods - Dear Data 100
// I wanted it to look hand drawn like the Dear Data postcards,
// so the blobs are wobbly and the colours are like coloured pencils.
// Colour = mood, left to right = date, top to bottom = time of day
// Size = how long I felt that way (time until my next entry)
// Press SPACE to replay the animation

String dataFile = "Dear Data 100.csv";   // my data file (in the data folder)

Table table;
ArrayList<Mood> moods = new ArrayList<Mood>();
Mood hovered = null;      // the blob the mouse is over
int replayFrame = 0;      // when the intro animation started

String[] moodNames = {"Happy", "Excited", "Calm", "Tired", "Bored", "Irritated", "Sad"};

// reasons from my spreadsheet categories
String[] reasons = {
  "friends, family, understanding my lectures",
  "good grade, going out, events, food",
  "relaxed, alone, peace",
  "after a long day, lack of sleep",
  "in a lecture, long journey home, waiting, at work",
  "hungry, annoyed, train delays, headache",
  "hurt by something, feeling unwell, wanting to go home"
};

color[] colours = new color[7];
int[] counts = new int[7];   // how many times I felt each mood

PGraphics paper;             // the paper background
PFont hand;                  // handwriting font
color ink;


void setup() {
  size(1200, 750);
  smooth(8);

  ink = color(60, 52, 45);

  // coloured pencil versions of my spreadsheet colours
  colours[0] = color(240, 190, 0);    // Happy
  colours[1] = color(135, 60, 175);   // Excited
  colours[2] = color(95, 175, 65);    // Calm
  colours[3] = color(125, 125, 130);  // Tired
  colours[4] = color(240, 140, 25);   // Bored
  colours[5] = color(215, 45, 45);    // Irritated
  colours[6] = color(55, 125, 205);   // Sad

  hand = createFont("Segoe Print", 32);
  textFont(hand);

  makePaper();
  loadMyData();

  // work out how long each mood lasted (until my next entry)
  for (int i = 0; i < moods.size(); i++) {
    Mood m = moods.get(i);
    int minsLasted;
    if (i < moods.size() - 1) {
      Mood next = moods.get(i + 1);
      minsLasted = (next.day * 1440 + next.minutes) - (m.day * 1440 + m.minutes);
    } else {
      minsLasted = 1440 - m.minutes;   // last entry lasts until midnight
    }
    m.setSize(minsLasted);
  }
}


// load my data and make a Mood object for each row
// it looks through each row for the date (has /), the time (has :) and a mood word
void loadMyData() {
  table = loadTable(dataFile);
  int number = 0;
  for (int i = 0; i < table.getRowCount(); i++) {
    TableRow row = table.getRow(i);
    String date = "";
    String time = "";
    String moodName = "";
    String cause = "";

    for (int c = 0; c < table.getColumnCount(); c++) {
      String cell = row.getString(c);
      if (cell == null) continue;
      cell = trim(cell);

      if (date.equals("") && cell.indexOf('/') > 0) {
        date = cell;
      } else if (time.equals("") && cell.indexOf(':') > 0) {
        time = cell;
      } else if (moodName.equals("") && isMood(cell)) {
        moodName = cell;
        if (c + 1 < table.getColumnCount() && row.getString(c + 1) != null) {
          cause = trim(row.getString(c + 1));
        }
      }
    }

    if (date.equals("") || time.equals("") || moodName.equals("")) continue;

    number++;
    Mood m = new Mood(number, date, time, moodName, cause);
    moods.add(m);
    counts[m.type]++;
  }
  println("Loaded " + moods.size() + " moods");
}


// checks if a word is one of my 7 moods
boolean isMood(String word) {
  for (int i = 0; i < moodNames.length; i++) {
    if (moodNames[i].equalsIgnoreCase(word)) return true;
  }
  return false;
}


// cream paper with little specks so it looks like a real postcard
void makePaper() {
  paper = createGraphics(width, height);
  paper.beginDraw();
  paper.background(247, 241, 227);
  paper.noStroke();
  for (int i = 0; i < 7000; i++) {
    paper.fill(random(150, 200), random(135, 175), random(100, 140), random(8, 28));
    float s = random(0.8, 2.5);
    paper.ellipse(random(width), random(height), s, s);
  }
  paper.endDraw();
}


void draw() {
  image(paper, 0, 0);

  drawAxes();

  // find which blob the mouse is over
  hovered = null;
  for (Mood m : moods) {
    if (m.isMouseOver()) {
      hovered = m;
    }
  }

  for (Mood m : moods) {
    m.display();
  }

  drawKey();

  if (hovered != null) {
    hovered.showInfo();
  }
}


void keyPressed() {
  if (key == ' ') {
    replayFrame = frameCount;   // replay the intro
  }
}


// a slightly wobbly circle so it looks hand drawn
void wobblyCircle(float cx, float cy, float d, float seed) {
  beginShape();
  for (int i = 0; i < 40; i++) {
    float a = TWO_PI * i / 40;
    float wobble = noise(seed + cos(a) * 0.8 + 1, seed + sin(a) * 0.8 + 1);
    float r = d / 2 * (0.88 + wobble * 0.24);
    vertex(cx + cos(a) * r, cy + sin(a) * r);
  }
  endShape(CLOSE);
}


// a slightly wobbly line like a pencil line
void pencilLine(float x1, float y1, float x2, float y2, float seed) {
  noFill();
  beginShape();
  for (int i = 0; i <= 20; i++) {
    float t = i / 20.0;
    float x = lerp(x1, x2, t) + (noise(seed + t * 3) - 0.5) * 3;
    float y = lerp(y1, y2, t) + (noise(seed + 50 + t * 3) - 0.5) * 3;
    vertex(x, y);
  }
  endShape();
}


void drawAxes() {
  // title
  fill(ink);
  textAlign(LEFT, BASELINE);
  textSize(34);
  text("My 100 Moods", 40, 55);
  textSize(14);
  fill(ink, 180);
  text("13th - 29th October 2026   ~   each blob is a moment I wrote down how I felt", 40, 82);
  textAlign(RIGHT, BASELINE);
  textSize(12);
  text("(press space to replay)", 830, 82);

  // times down the left side
  textSize(12);
  textAlign(RIGHT, CENTER);
  for (int h = 0; h <= 24; h += 6) {
    float y = map(h * 60, 0, 1440, 110, 640);
    stroke(ink, 60);
    strokeWeight(1);
    pencilLine(110, y, 830, y, h * 10);
    noStroke();
    fill(ink, 170);
    text(nf(h, 2) + ":00", 98, y);
  }

  // a faint line for each day and the dates along the bottom
  textAlign(CENTER, TOP);
  for (int d = 0; d <= 16; d++) {
    float x = map(d, 0, 16, 120, 820);
    stroke(ink, 25);
    pencilLine(x, 110, x, 640, 300 + d * 7);
    noStroke();
    fill(ink, 170);
    text(13 + d, x, 652);
  }
  fill(ink);
  textSize(14);
  text("October", 470, 678);
}


void drawKey() {
  // card
  noStroke();
  fill(252, 248, 238);
  rect(870, 95, 300, 615);
  stroke(ink, 150);
  strokeWeight(1.3);
  pencilLine(870, 95, 1170, 95, 900);
  pencilLine(1170, 95, 1170, 710, 910);
  pencilLine(1170, 710, 870, 710, 920);
  pencilLine(870, 710, 870, 95, 930);

  fill(ink);
  textAlign(LEFT, TOP);
  textSize(24);
  text("Key", 890, 102);

  // each mood with its colour, how often, and reasons
  for (int i = 0; i < moodNames.length; i++) {
    float ky = 142 + i * 64;

    noStroke();
    fill(colours[i], 110);
    wobblyCircle(902, ky + 12, 24, i * 20);
    noFill();
    stroke(colours[i]);
    strokeWeight(1.3);
    wobblyCircle(902, ky + 12, 24, i * 20 + 5);

    noStroke();
    fill(ink);
    textSize(15);
    text(moodNames[i] + " (" + counts[i] + ")", 922, ky);

    // little bar showing how often
    fill(colours[i], 150);
    rect(1055, ky + 10, counts[i] * 4, 7, 3);

    fill(ink, 170);
    textSize(11);
    textLeading(15);
    text(reasons[i], 922, ky + 24, 235, 40);
  }

  // how to read it
  fill(ink);
  textSize(12);
  text("bigger blob = felt that way for longer", 890, 600);
  text("left to right = date", 890, 620);
  text("top to bottom = time of day", 890, 640);
  text("hover over a blob to see why", 890, 660);
}


// ---------------------------------------------------------
// Mood class - one object for each of my 100 entries
// ---------------------------------------------------------
class Mood {
  int number, day, minutes, type;
  String date, time, name, cause;
  float x, y, size, seed;

  Mood(int n, String d, String t, String moodName, String c) {
    number = n;
    date = d;
    time = t;
    name = moodName;
    cause = c;

    // day number: 13th October = 0, 29th October = 16
    String[] dateParts = split(d, '/');
    day = int(dateParts[0]) - 13;

    // time in minutes after midnight
    String[] timeParts = split(t, ':');
    minutes = int(timeParts[0]) * 60 + int(timeParts[1]);

    // find which mood it is (0 to 6)
    type = 0;
    for (int i = 0; i < moodNames.length; i++) {
      if (moodNames[i].equalsIgnoreCase(moodName)) {
        type = i;
      }
    }

    x = map(day, 0, 16, 120, 820);
    y = map(minutes, 0, 1440, 110, 640);
    seed = random(1000);   // so every blob has its own wobble
  }

  void setSize(int minsLasted) {
    size = map(constrain(minsLasted, 15, 600), 15, 600, 22, 100);
  }

  void display() {
    // intro animation: each blob appears in the order I logged them
    float grow = constrain((frameCount - replayFrame - number * 2) / 15.0, 0, 1);
    if (grow == 0) return;

    // fade the others when hovering over one
    float fade = 1;
    if (hovered != null && hovered != this) fade = 0.35;

    color c = colours[type];
    float s = size * grow;
    if (hovered == this) s = s * 1.25;

    // watercolour style fill
    noStroke();
    fill(c, 45 * fade);
    wobblyCircle(x, y, s, seed);
    fill(c, 35 * fade);
    wobblyCircle(x + 1, y - 1, s * 0.65, seed + 5);

    // pencil rings
    noFill();
    stroke(c, 210 * fade);
    strokeWeight(1.4);
    wobblyCircle(x, y, s, seed + 10);
    stroke(c, 130 * fade);
    strokeWeight(1);
    wobblyCircle(x, y, s * 0.6, seed + 20);
    if (s > 50) {
      wobblyCircle(x, y, s * 0.3, seed + 30);
    }

    // ink dot in the middle
    noStroke();
    fill(c, 255 * fade);
    ellipse(x, y, 7, 7);
  }

  boolean isMouseOver() {
    return dist(mouseX, mouseY, x, y) < 12;
  }

  // a little sticky note with the details
  void showInfo() {
    float bx = mouseX + 18;
    if (bx + 250 > width) {
      bx = mouseX - 268;   // stop the note going off the screen
    }

    pushMatrix();
    translate(bx, mouseY);
    rotate(-0.025);

    noStroke();
    fill(0, 25);
    rect(4, 4, 250, 78);             // shadow
    fill(255, 244, 175);
    rect(0, 0, 250, 78);             // note

    textAlign(LEFT, TOP);
    fill(ink, 170);
    textSize(11);
    text("#" + number + "   " + date + "   " + time, 12, 8);
    fill(colours[type]);
    textSize(17);
    text(name, 12, 24);
    fill(ink);
    textSize(12);
    text(cause, 12, 50);
    popMatrix();
  }
}
