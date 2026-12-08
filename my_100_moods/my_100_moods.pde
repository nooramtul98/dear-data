// Representing my 100 moods between 13th and 29th October 2026

String dataFile = "Dear Data 100.csv"; // the data file

Table table;
ArrayList<Mood> moods = new ArrayList<Mood>();

String[] moodNames = {"Happy", "Excited", "Calm", "Tired", "Bored", "Irritated", "Sad"};

// reasons from spreadsheet for moods
String[] reasons = {
  "friends, family, understanding my lectures", // reasons for happy
  "good grade, going out, events, food", // reasons for excited
  "relaxed, alone, peace", // reasons for calm
  "after a long day, lack of sleep", // reasons for tired
  "in a lecture, long journey home, waiting, at work", // reasons for bored
  "hungry, annoyed, train delays, headache", // reasons for irritated
  "hurt by something, feeling unwell, wanting to go home" // reasons for sad
};


color[] colours = new color[7];
color bg, panel, textMain, textSoft, gridLine;
PFont font;
int replayFrame = 0; // circles start to appear 


void setup() {
  size(1200, 750); // size of window, width and height
  smooth(8); // quality level

// theme colours
  bg       = color(20, 22, 30); // navy background
  panel    = color(30, 33, 44); // key and hover box
  textMain = color(235, 236, 240); // titles and text
  textSoft = color(150, 155, 172); // less important text
  gridLine = color(48, 52, 66); // grid lines

  colours[0] = color(246, 213, 92); // happy - yellow
  colours[1] = color(180, 151, 231); // excited - purple
  colours[2] = color(123, 211, 137); // calm - green
  colours[3] = color(167, 177, 194); //` tired - grey
  colours[4] = color(244, 162, 97); // bored - orange 
  colours[5] = color(239, 111, 108); // irritated - red
  colours[6] = color(93, 173, 226); // sad - blue

  font = createFont("OCR A Extended", 32); // robotic font
  textFont(font);

  loadMyData(); // reads CSV file and makes object on the mood for each of the entries
  
  // working out how long eaach mood lasted - until the next entry
  // goes through each mood one by one and stores how many minutes one lasts
  for (int i = 0; i < moods.size(); i++) {
    Mood m = moods.get(i);
    int minsLasted;
    // moves onto the next unless it is the last entry
    if (i < moods.size() - 1) {
      Mood next = moods.get(i + 1);
      minsLasted = (next.day * 1440 + next.minutes) - (m.day * 1440 + m.minutes);
    } else {
      minsLasted = 1440 - m.minutes; // last entry is valid until 12am
    }
    m.setSize(minsLasted); // makes circle bigger if the mood lasted longer than others
  }
}

// loads data and makes mood object for each row
void loadMyData() {
  table = loadTable(dataFile); // CSV opened as a table 
  int number = 0;
  for (int i = 0; i < table.getRowCount(); i++) {
    TableRow row = table.getRow(i);
    String date = "";
    String time = "";
    String moodName = "";
    String cause = "";

    for (int c = 0; c < table.getColumnCount(); c++) { // checks all cells in a row
      String cell = row.getString(c);
      if (cell == null) continue; // empty cells skipped
      cell = trim(cell);

      if (date.equals("") && cell.indexOf('/') > 0) { // date is has /
        date = cell;
      } else if (time.equals("") && cell.indexOf(':') > 0) { // time if has :
        time = cell;
      } else if (moodName.equals("") && isMood(cell)) { // matches a mood
        moodName = cell;
        // cause is next to mood
        if (c + 1 < table.getColumnCount() && row.getString(c + 1) != null) {
          cause = trim(row.getString(c + 1));
        }
      }
    }
    // skipping headers and empty rows
    if (date.equals("") || time.equals("") || moodName.equals("")) continue;

    number++; // next entry
    moods.add(new Mood(number, date, time, moodName, cause)); // create and add a new object
  }
  println("Loaded " + moods.size() + " moods"); // to check if it worked in console - "Loaded 100 moods"
}

// checking if a word is one of the seven moods
boolean isMood(String word) {
  for (int i = 0; i < moodNames.length; i++) {
    if (moodNames[i].equalsIgnoreCase(word)) return true;
  }
  return false;
}

void draw() {
  background(bg);
  drawAxes(); 
  for (Mood m : moods) { // draws every circle (moods)
    m.display();
  }
  drawKey(); // key to understand the moods
  for (Mood m : moods) { // details of cirrcles 
    if (m.isMouseOver()) {
      m.showInfo();
      break;
    }
  }
}

// animation starts again if space is pressed
void keyPressed() {
  if (key == ' ') {
    replayFrame = frameCount;  
  }
}

void drawAxes() {
  // title
  fill(textMain);
  textAlign(LEFT, BASELINE);
  textSize(30);
  text("MY 100 MOODS", 40, 55);
  textSize(13);
  fill(textSoft);
  text("13-29 OCTOBER 2026  //  EACH CIRCLE = ONE MOMENT I LOGGED HOW I FELT", 40, 82);
  // times on the side
  textSize(12);
  textAlign(RIGHT, CENTER);
  for (int h = 0; h <= 24; h += 6) {
    float y = map(h * 60, 0, 1440, 110, 640);
    stroke(gridLine);
    strokeWeight(1);
    line(110, y, 830, y);
    noStroke();
    fill(textSoft);
    text(nf(h, 2) + ":00", 98, y);
  }
  // line for each day with the date
  textAlign(CENTER, TOP);
  for (int d = 0; d <= 16; d++) {
    float x = map(d, 0, 16, 120, 820);
    stroke(gridLine, 120);
    line(x, 110, x, 640);
    noStroke();
    fill(textSoft);
    text(13 + d, x, 652);
  }
  fill(textMain);
  textSize(13);
  text("OCTOBER", 470, 678);
}

// key box on the right side
void drawKey() {
  fill(panel);
  stroke(gridLine);
  strokeWeight(1);
  rect(870, 95, 300, 615, 8);

  fill(textMain);
  noStroke();
  textAlign(LEFT, TOP);
  textSize(20);
  text("KEY", 890, 110);

  // including the moods with their reasons in the appropriate colour
  for (int i = 0; i < moodNames.length; i++) {
    float ky = 150 + i * 62;

    fill(colours[i], 110); // circles are see-through
    stroke(colours[i]);
    strokeWeight(1.5);
    ellipse(902, ky + 8, 18, 18);

    noStroke();
    fill(colours[i]);
    textSize(14);
    text(moodNames[i].toUpperCase(), 922, ky);

    fill(textSoft);
    textSize(11);
    text(reasons[i], 922, ky + 21, 238, 36);
  }

  // how to read the data
  fill(textMain);
  textSize(11);
  text("BIGGER = FELT IT FOR LONGER", 890, 600);
  text("ACROSS = DATE", 890, 620);
  text("DOWN   = TIME OF DAY", 890, 640);
  text("HOVER  = SEE THE CAUSE", 890, 660);
  text("SPACE  = REPLAY", 890, 680);
}

// mood class , one object per entry (100)
class Mood {
  int number, day, minutes, type; // what mood?
  String date, time, name, cause;
  float x, y, size; // where to draw data

  // constructor runs once when each object is made
  Mood(int n, String d, String t, String moodName, String c) {
    number = n;
    date = d;
    time = t;
    name = moodName;
    cause = c;

   // day
    String[] dateParts = split(d, '/');
    day = int(dateParts[0]) - 13;

  // time
    String[] timeParts = split(t, ':');
    minutes = int(timeParts[0]) * 60 + int(timeParts[1]);

  // finding out mood to select a colour 
    type = 0;
    for (int i = 0; i < moodNames.length; i++) {
      if (moodNames[i].equalsIgnoreCase(moodName)) {
        type = i;
      }
    }

    // convertingg value range for position
    x = map(day, 0, 16, 120, 820);
    y = map(minutes, 0, 1440, 110, 640);
  }

  void setSize(int minsLasted) {
    size = map(constrain(minsLasted, 15, 600), 15, 600, 20, 90); // ensures circles aren't too tiny or large
  }

  // circles grow from 0 (nothing) to 1 (full)
  void display() {
    float grow = constrain((frameCount - replayFrame - number * 3) / 15.0, 0, 1);
    if (grow == 0) return; 

    color c = colours[type];
    float s = size * grow;

    // transparent to be able to see overlapping circles
    fill(c, 70);
    stroke(c);
    strokeWeight(1.5);
    ellipse(x, y, s, s);

    // dot in middle of circle
    noStroke();
    fill(c);
    ellipse(x, y, 6 * grow, 6 * grow);
  }

  // true if the mouse is 10 pixels away from centre of the circle
  boolean isMouseOver() {
    return dist(mouseX, mouseY, x, y) < 10;
  }

  // box with info on entry
  void showInfo() {
    float bx = mouseX + 15;
    if (bx + 250 > width) {
      bx = mouseX - 265;   
    }

    fill(panel);
    stroke(colours[type]);
    strokeWeight(2);
    rect(bx, mouseY, 250, 72, 6);

    noStroke();
    textAlign(LEFT, TOP);
    fill(textSoft);
    textSize(11);
    text("#" + number + "  " + date + "  " + time, bx + 10, mouseY + 8); // joining the text
    fill(colours[type]);
    textSize(15);
    text(name.toUpperCase(), bx + 10, mouseY + 26);
    fill(textMain);
    textSize(12);
    text(cause, bx + 10, mouseY + 48);
  }
}
