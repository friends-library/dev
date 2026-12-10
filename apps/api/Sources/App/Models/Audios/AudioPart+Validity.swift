extension AudioPart {
  func validate() async throws {
    // while recording sewel chapter by chapter, we have a 25 second
    // "note to the listener" which is special cased, because it is so small
    let isTempNoteToListener = title == "Nota para el oyente"

    if !isTempNoteToListener, mp3SizeHq < 2_000_000, mp3SizeHq != 0 {
      throw self.invalid("mp3 size hq too small \(mp3SizeHq)")
    }

    if !isTempNoteToListener, mp3SizeLq < 1_000_000, mp3SizeLq != 0 {
      throw self.invalid("mp3 size lq too small \(mp3SizeLq)")
    }

    if mp3SizeLq == mp3SizeHq, mp3SizeHq != 0 {
      throw self.invalid("mp3 lq/hq same size \(mp3SizeLq)")
    }

    if mp3SizeLq >= mp3SizeHq, mp3SizeLq != 0 {
      throw self.invalid("mp3 lq larger than hq, \(mp3SizeLq) >= \(mp3SizeHq)")
    }

    if isPublished, duration < 200, !isTempNoteToListener {
      throw self.invalid("short duration \(duration)")
    }

    if title.isEmpty || title.containsUnpresentableSubstring {
      throw self.invalid("empty or unpresentable title \(title)")
    }

    if order < 1 {
      throw self.invalid("order < 1 \(order)")
    }

    if !chapters.allSatisfy({ $0 >= 0 }) {
      throw self.invalid("negative chapter \(chapters)")
    }

    var prevChapter = chapters.first - 1
    for chapter in chapters {
      if chapter != prevChapter + 1 {
        throw self.invalid("non-sequenced chapter \(chapters)")
      }
      prevChapter = chapter
    }
  }
}
