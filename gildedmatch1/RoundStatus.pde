class RoundStatus {
  int correct;
  int chances;
  int feedbackFrames;
  boolean matchRank;

  // Start with full chances and a rank match.
  RoundStatus() {
    correct = 0;
    chances = MAX_CHANCES;
    matchRank = true;
  }

  // End the game when the player reaches the goal or runs out of chances.
  boolean finished() {
    return correct >= WIN_SCORE || chances <= 0;
  }

  // Count down the short pause after a missed match.
  void update() {
    if (feedbackFrames > 0) {
      feedbackFrames--;
    }
  }

  // Show progress and lives as shapes on the table edge.
  void display() {
    // Fill one gold diamond for each good match.
    for (int point = 0; point < WIN_SCORE; point++) {
      int x = 106 + point * 32;
      stroke(GOLD);
      strokeWeight(2);
      if (point < correct) {
        fill(GOLD);
      } else {
        noFill();
      }
      quad(x, 25, x + 10, 35, x, 45, x - 10, 35);
    }
    // Keep lost hearts visible as dim shapes.
    for (int life = 0; life < MAX_CHANCES; life++) {
      int ink = GOLD;
      if (life >= chances) {
        ink = 0xff48364a;
      }
      drawSuit(HEARTS, 696 + life * 41, 35, 25, ink);
    }
  }
}
