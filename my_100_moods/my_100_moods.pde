String dataFile = "Dear Data 100.csv";   // my data file (in the data folder)

Table table;
ArrayList<Mood> moods = new ArrayList<Mood>();

String[] moodNames = {"Happy", "Excited", "Calm", "Tired", "Bored", "Irritated", "Sad"};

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
color bg, panel, textMain, textSoft, gridLine;
PFont font;
int replayFrame = 0;


void setup() {
  size(1200, 750);
  smooth(8);

  bg       = color(20, 22, 30);
  panel    = color(30, 33, 44);
  textMain = color(235, 236, 240);
  textSoft = color(150, 155, 172);
  gridLine = color(48, 52, 66);

  colours[0] = color(246, 213, 92);   
  colours[1] = color(180, 151, 231);  
  colours[2] = color(123, 211, 137);  
  colours[3] = color(167, 177, 194);  
  colours[4] = color(244, 162, 97);   
  colours[5] = color(239, 111, 108);  
  colours[6] = color(93, 173, 226);   

  font = createFont("OCR A Extended", 32);
  textFont(font);

  loadMyData();

  for (int i = 0; i < moods.size(); i++) {
    Mood m = moods.get(i);
    int minsLasted;
    if (i < moods.size() - 1) {
      Mood next = moods.get(i + 1);
      minsLasted = (next.day * 1440 + next.minutes) - (m.day * 1440 + m.minutes);
    } else {
      minsLasted = 1440 - m.minutes; 
    }
    m.setSize(minsLasted);
  }
}
