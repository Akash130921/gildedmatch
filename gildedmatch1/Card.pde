class Card {
  int rank;
  int suit;
  int flashFrames;
  int framesMoving;
  final int SLIDE_HALF_FRAMES = 10;

  PVector position;
  PVector destination = new PVector();
  PVector velocity = new PVector();
  PVector acceleration = new PVector();

  // Give each card a rank, a suit and a starting place on the table.
  Card(int rank, int suit, float x, float y) {
    this.rank = rank;
    this.suit = suit;
    position = new PVector(x, y);
  }

  // Check clicks against the visible card area.
  boolean contains(float x, float y) {
    return abs(x - position.x) <= CARD_WIDTH / 2
      && abs(y - position.y) <= CARD_HEIGHT / 2;
  }

  // Set up a slide that speeds up and then slows down.
  void slideTo(float x, float y) {
    destination.x = x;
    destination.y = y;
    velocity.x = 0;
    velocity.y = 0;
    // Divide the distance across the speeding-up and braking halves.
    int slideDistanceFactor = SLIDE_HALF_FRAMES * SLIDE_HALF_FRAMES;
    acceleration.x = (x - position.x) / slideDistanceFactor;
    acceleration.y = (y - position.y) / slideDistanceFactor;
    framesMoving = SLIDE_HALF_FRAMES * 2;
  }

  // Update error feedback and advance the slide by one frame.
  void update() {
    if (flashFrames > 0) {
      flashFrames--;
    }
    if (framesMoving == 0) {
      return;
    }
    if (framesMoving == SLIDE_HALF_FRAMES) {
      // Reverse acceleration halfway through so the card brakes near the target.
      acceleration.x = -acceleration.x;
      acceleration.y = -acceleration.y;
    }
    velocity.add(acceleration);
    position.add(velocity);
    framesMoving--;
    if (framesMoving == 0) {
      // Snap to the exact end point to avoid small rounding errors.
      position.x = destination.x;
      position.y = destination.y;
    }
  }

  // Draw the frame, skull portrait and symbols for this card.
  void display(int edge) {
    float x = position.x;
    float y = position.y;
    int face = 0xff1d1720;
    int accent = 0xff653247;
    if (suit == HEARTS || suit == DIAMONDS) {
      accent = 0xffaa3a48;
    }
    // The error flash takes priority over the moving-card highlight.
    if (flashFrames > 0) {
      face = 0xff582331;
      edge = RED;
    } else if (framesMoving > 0) {
      edge = IVORY;
    }

    panel(x + 6, y + 8, CARD_WIDTH, CARD_HEIGHT, 13, SHADOW, SHADOW);
    panel(x, y, CARD_WIDTH, CARD_HEIGHT, 13, 0xff171319, edge);
    panel(x, y, CARD_WIDTH - 8, CARD_HEIGHT - 8, 10, face, 0xff715546);
    panel(x, y, CARD_WIDTH - 15, CARD_HEIGHT - 15, 8, face, 0xff45313f);
    drawFineWear(x, y);
    // If the picture is missing, I drew a skull out of shapes as a backup.
    if (skullImage == null || skullImage.width <= 0 || skullImage.height <= 0) {
      drawSeal(x, y + 11, 0.66f, 0xffbd9c63, accent);
    } else {
      // Show just the rectangle around the skull, leaving a little background around it.
      int cropLeft = 188;
      int cropTop = 146;
      int cropRight = 424;
      int cropBottom = 466;
      float portraitHeight = 72;
      float portraitWidth = portraitHeight * (cropRight - cropLeft) / (cropBottom - cropTop);
      float portraitTop = y + 1 - portraitHeight / 2;
      panel(x, y + 1, portraitWidth + 12, portraitHeight + 10, 4, SHADOW, accent);
      image(skullImage, x - portraitWidth / 2, portraitTop, portraitWidth, portraitHeight,
        cropLeft, cropTop, cropRight, cropBottom);
    }

    int symbolInk = IVORY;
    if (suit == HEARTS || suit == DIAMONDS) {
      symbolInk = RED;
    }
    drawNumber(rank, x - 36, y - 59, 24, IVORY);
    drawSuit(suit, x + 36, y - 57, 24, symbolInk);
    drawSuit(suit, x - 37, y + 64, 16, symbolInk);
    drawNumber(rank, x + 36, y + 64, 16, IVORY);

    stroke(BRASS);
    strokeWeight(1);
    line(x - 32, y + 50, x - 12, y + 50);
    line(x + 12, y + 50, x + 32, y + 50);
    drawDiamond(x, y + 50, 3, GOLD);
  }
}
