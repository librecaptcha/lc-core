package lc.captchas

import com.sksamuel.scrimage.ImmutableImage
import java.awt.image.BufferedImage
import org.scalatest.funsuite.AnyFunSuite

class FilterChallengeSpec extends AnyFunSuite {
  test("filter variants accept a valid smear distance") {
    val image = ImmutableImage.fromAwt(new BufferedImage(350, 100, BufferedImage.TYPE_INT_RGB))

    Seq(new FilterType1, new FilterType2).foreach { filterType =>
      assert(filterType.applyFilter(image, hardLevel = false) != null)
    }
  }
}
