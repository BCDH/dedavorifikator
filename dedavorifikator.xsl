<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    xmlns:trans="http://transpoetika.org/ns" exclude-result-prefixes="xs trans w" version="2.0">

    <!--VERSION: 1.1.0-->

    <!-- 1. Conversion parameters and output -->
    <!-- Use an absolute URI for secondary output when no principal output URI is set. -->
    <xsl:param name="report-uri" as="xs:string" select="''"/>
    <xsl:param name="styles-uri" as="xs:string" select="''"/>
    <xsl:param name="strict" as="xs:boolean" select="false()"/>
    <xsl:param name="source-sha256" as="xs:string" select="''"/>
    <xsl:param name="converter-revision" as="xs:string" select="''"/>
    <xsl:param name="part-name" as="xs:string" select="'word/document.xml'"/>
    <xsl:output method="xml" indent="no"/>

    <!-- 2. Word fonts for converted text -->
    <xsl:variable name="main-font" as="xs:string" select="'Cambria'"/>
    <xsl:variable name="old-cyrillic-font" as="xs:string" select="'Bukyvede'"/>

    <!-- 3. Base character mappings (C00 fontovi.pdf, pp. 1–4)
         The numbers are legacy font slots. Each column aligns with the source
         code points in its own range. A question mark reserves an unknown slot
         except at the literal question mark. Exact glyphs in section 6 win.
         Latin and Cyrillic rows are shared with their accent fonts.
         C00R uses the Cyrillic rows with its own quotation marks.
         Leave editorial interpretation of #, $ and & to the source project. -->
    <xsl:variable name="ranges" as="element(ranges)">
        <ranges>
            <!-- Additional input characters outside the numbered ranges. -->
            <aliases>
                <source>гвЊбпЉ</source>
                <latin>ъь“łѣ]</latin>
                <cyrillic>ъь“ыѣ]</cyrillic>
                <old-cyrillic>ъь“ыѣ]</old-cyrillic>
                <greek>ъь“ыѣ]</greek>
            </aliases>
            <range start="33" end="47">
                <source>!"#$%&amp;'()*+,-./</source>
                <latin>!“#$%&amp;‘()*+,-./</latin>
                <cyrillic>!“#$%&amp;'()*+,-./</cyrillic>
                <old-cyrillic>!“≠×%№‘()*+,-./</old-cyrillic>
                <greek>!“#$%ϝ‘()*+,-./</greek>
            </range>
            <range start="48" end="63">
                <source>0123456789:;&lt;=&gt;?</source>
                <latin>0123456789:;&lt;=&gt;?</latin>
                <cyrillic>0123456789:;&lt;=&gt;?</cyrillic>
                <old-cyrillic>·?????єѥӡꙁ:;&lt;=&gt;?</old-cyrillic>
                <greek>0123456789:;&lt;=&gt;?</greek>
            </range>
            <range start="64" end="79">
                <source>@ABCDEFGHIJKLMNO</source>
                <latin>ŽABCDEFGHIJKLMNO</latin>
                <cyrillic>ЖАБЦДЕФГХИЈКЛМНО</cyrillic>
                <old-cyrillic>ЖАБЦДЕФГХИЇКЛМНО</old-cyrillic>
                <greek>¨ΑΒΧΔΕΦΓΗΙῳΚΛΜΝΟ</greek>
            </range>
            <range start="80" end="95">
                <source>PQRSTUVWXYZ[\]^_</source>
                <latin>PQRSTUVWXYZŠĐĆČ_</latin>
                <cyrillic>ПЉРСТУВЊЏЏЗШЂЋЧ_</cyrillic>
                <old-cyrillic>ПЉРСТУВЊЏЪꙀШЂЋЧ_</old-cyrillic>
                <greek>ΠΘΡΣΤΥῃΩΞΨΖ[&#x1FEF;]&#x0311;_</greek>
            </range>
            <range start="96" end="111">
                <source>`abcdefghijklmno</source>
                <latin>žabcdefghijklmno</latin>
                <cyrillic>жабцдефгхијклмно</cyrillic>
                <old-cyrillic>жабцдефгхиїклмно</old-cyrillic>
                <greek>῾αβχδεφγηιςκλμνο</greek>
            </range>
            <range start="112" end="126">
                <source>pqrstuvwxyz{|}~</source>
                <latin>pqrstuvwxyzšđćč</latin>
                <cyrillic>пљрстувњџџзшђћч</cyrillic>
                <old-cyrillic>пљрстувњџъꙁшђћч</old-cyrillic>
                <greek>πθρστυᾳωξψζ{|}~</greek>
            </range>
            <range start="130" end="140">
                <source>‚ƒ„…†‡ˆ‰Š‹Œ</source>
                <latin>‚ƒ„…†§ˆ[]~“</latin>
                <cyrillic>‚ƒ„…†§ˆ[]~“</cyrillic>
                <old-cyrillic>‚ꙿ„…†§ˆ[]~“</old-cyrillic>
                <greek>‚ƒ„…†§ˆ[]~“</greek>
            </range>
            <range start="145" end="156">
                <source>‘’“”•–—˜™š›œ</source>
                <latin>‘’“”•–—˜™£×„</latin>
                <cyrillic>‘’“”•–—˜™іı„</cyrillic>
                <old-cyrillic>‘’“”•–—˜™іı„</old-cyrillic>
                <greek>‘’“”•–—˜™ιι„</greek>
            </range>
            <range start="159" end="159">
                <source>Ÿ</source>
                <latin>ß</latin>
                <cyrillic>?</cyrillic>
                <old-cyrillic>Ѯ</old-cyrillic>
                <greek>ϕ</greek>
            </range>
            <range start="161" end="167">
                <source>¡¢£¤¥¦§</source>
                <latin>←→↑↓{¦C</latin>
                <cyrillic>←→Ґґ{¦C</cyrillic>
                <old-cyrillic>Чч???¦C</old-cyrillic>
                <greek>←→↓↑{¦C</greek>
            </range>
            <range start="169" end="179">
                <source>©ª«¬&#x00AD;®¯°±²³</source>
                <latin>¿†}¬-D⎺|‿‿ǯ</latin>
                <cyrillic>Ѿѿ}¬-D⎺|‿‿ǯ</cyrillic>
                <old-cyrillic>Ѿѿ????⎺|???</old-cyrillic>
                <greek>ῼ?}¬-?‾|???</greek>
            </range>
            <range start="180" end="189">
                <source>´µ¶·¸¹º»¼½</source>
                <latin>Ʒ'X·&lt;&gt;ṛṛ«»</latin>
                <cyrillic>Ʒ'X·&lt;&gt;??«»</cyrillic>
                <old-cyrillic>???НҤҥ?҂?ъ</old-cyrillic>
                <greek>??··‹›?«»͵</greek>
            </range>
            <range start="190" end="207">
                <source>¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏ</source>
                <latin>¾˚DŁЬЪØÆŒI?ɱ?'ðŐϑ\</latin>
                <cyrillic>.˚ЯЫЬЪЮЭЩІЙѪѦꙖѨѤѬѢ</cyrillic>
                <old-cyrillic>ы?ЯЫЬЪЮЭЩІЙѪѦꙖѨѤѬѢ</old-cyrillic>
                <greek>?˚⏓?‒?⏑|‖῝῍῎῞῏῟΅῾&#x1FFD;</greek>
            </range>
            <range start="208" end="220">
                <source>ÐÑÒÓÔÕÖ×ØÙÚÛÜ</source>
                <latin>?ȚŰ＞Șʌʒ×ɔʃʔƟÇ</latin>
                <cyrillic>?ѠЇЄꙊѲЅ×тѰЩѺѴ</cyrillic>
                <old-cyrillic>?ѠЇЄꙊѲЅ×тѰЩѺѴ</old-cyrillic>
                <greek>⇔⇐⇑⇒⇓ϒ±×≤≥×∝∂</greek>
            </range>
            <range start="221" end="239">
                <source>ÝÞßàáâãäåæçèéêëìíîï</source>
                <latin>Ý€LdłьъøæœVŋſə‚?őż‿</latin>
                <cyrillic>Ё€Lяыьъюэщ?йѫѧꙗѩѥѭѣ</cyrillic>
                <old-cyrillic>ꙑы?яыьъюэщ?йѫѧꙗѩѥѭѣ</old-cyrillic>
                <greek>??÷↙ϡϝϛϘ?※ϑ϶∀≅∴⊥≈≠≡</greek>
            </range>
            <range start="241" end="253">
                <source>ñòóôõö÷øùúûüý</source>
                <latin>țű＜ș?g÷ļņŗĭçý</latin>
                <cyrillic>ѡїєꙋѳѕ÷пѱщѻѵё</cyrillic>
                <old-cyrillic>ѡ?єꙋѻѕ?ꙃѱщ?ѵ?</old-cyrillic>
                <greek>∅⊕⊗∇⟨⟩÷♣♦♥♠↔?</greek>
            </range>
            <range start="255" end="255">
                <source>ÿ</source>
                <latin>ÿ</latin>
                <cyrillic>?</cyrillic>
                <old-cyrillic>?</old-cyrillic>
                <greek>?</greek>
            </range>
        </ranges>
    </xsl:variable>

    <xsl:variable name="source-table" as="xs:string" select="string-join($ranges/*/source, '')"/>
    <xsl:variable name="latin-table" as="xs:string" select="string-join($ranges/*/latin, '')"/>
    <xsl:variable name="cyrillic-table" as="xs:string" select="string-join($ranges/*/cyrillic, '')"/>
    <xsl:variable name="old-cyrillic-table" as="xs:string" select="string-join($ranges/*/old-cyrillic, '')"/>
    <xsl:variable name="greek-table" as="xs:string" select="string-join($ranges/*/greek, '')"/>

    <xsl:variable name="rules" as="element(rules)">
        <rules>
            <base codes="C00L C00C C00R C00ST C00G"/>

            <!-- 4. Accent fonts (C00 fontovi.pdf, pp. 5–6)
                 Append these marks to each decoded letter in the listed fonts. -->
            <accent codes="C01ST" marks="&#x0303;"/>           <!-- tilde -->
            <accent codes="C02ST" marks="&#x0313;"/>           <!-- comma above -->
            <accent codes="C03ST" marks="&#x030F;"/>           <!-- double grave -->
            <accent codes="C04ST" marks="&#x0311;"/>           <!-- inverted breve -->
            <accent codes="C05ST" marks="&#x0314;"/>           <!-- reversed comma above -->
            <accent codes="C06ST" marks="&#x0300;"/>           <!-- grave -->
            <accent codes="C07ST" marks="&#x0301;"/>           <!-- acute -->
            <accent codes="C08ST" marks="&#x0313;&#x0301;"/>   <!-- comma above + acute -->
            <accent codes="C09ST" marks="&#x0483;"/>           <!-- titlo -->
            <accent codes="C01C C01L" marks="&#x0300;"/>       <!-- grave -->
            <accent codes="C02C C02L" marks="&#x0301;"/>       <!-- acute -->
            <accent codes="C03C C03L" marks="&#x030F;"/>       <!-- double grave -->
            <accent codes="C04C C04L" marks="&#x0311;"/>       <!-- inverted breve -->
            <accent codes="C05C C05L" marks="&#x0304;"/>       <!-- macron -->
            <accent codes="C06C C06L" marks="&#x030C;"/>       <!-- caron -->
            <accent codes="C07C C07L" marks="&#x030D;"/>       <!-- vertical line above -->
            <accent codes="C08C C08L" marks="&#x0302;"/>       <!-- circumflex -->
            <accent codes="C09C C09L" marks="&#x0306;"/>       <!-- breve -->
            <accent codes="C10C C10L" marks="&#x0307;"/>       <!-- dot above -->
            <accent codes="C11C C11L" marks="&#x0323;"/>       <!-- dot below -->
            <accent codes="C12C C12L" marks="&#x0308;"/>       <!-- diaeresis -->
            <accent codes="C13C C13L" marks="&#x032F;"/>       <!-- inverted breve below -->
            <accent codes="C14C C14L" marks="&#x0303;"/>       <!-- tilde -->
            <accent codes="C15C C15L" marks="&#x0325;"/>       <!-- ring below -->
            <accent codes="C16C C16L" marks="&#x0327;"/>       <!-- cedilla -->
            <accent codes="C17C C17L" marks="&#x0328;"/>       <!-- ogonek -->
            <accent codes="C18C C18L" marks="&#x030A;"/>       <!-- ring above -->
            <accent codes="C19C C19L" marks="&#x0304;&#x0301;"/><!-- macron + acute -->
            <accent codes="C20C C20L" marks="&#x0304;&#x0300;"/><!-- macron + grave -->
            <accent codes="C21C C21L" marks="&#x032E;"/>       <!-- breve below -->
            <accent codes="C22C C22L" marks="&#x0323;&#x0301;"/><!-- dot below + acute -->
            <accent codes="C23C C23L" marks="&#x0325;&#x0301;"/><!-- ring below + acute -->
            <accent codes="C24C C24L" marks="&#x0328;&#x0301;"/><!-- ogonek + acute -->
            <accent codes="C25C C25L" marks="&#x032C;"/>       <!-- caron below -->
            <accent codes="C26C C26L" marks="&#x0308;&#x0301;"/><!-- diaeresis + acute -->
            <accent codes="C28C C28L" marks="&#x0304;&#x0306;"/><!-- macron + breve -->
            <accent codes="C29C C29L" marks="&#x0327;&#x0301;"/><!-- cedilla + acute -->
            <accent codes="C30C C30L" marks="&#x0323;&#x030D;"/><!-- dot below + vertical line above -->
            <accent codes="C31C C31L" marks="&#x0304;&#x0304;"/><!-- macron + macron -->
            <accent codes="C32C C32L" marks="&#x030B;"/>       <!-- double acute -->
            <accent codes="C33C C33L" marks="&#x0313;&#x0301;"/><!-- comma above + acute -->
            <accent codes="C34C C34L" marks="&#x0307;&#x0303;"/><!-- dot above + tilde -->

            <!-- 5. Greek accent fonts (C00 fontovi.pdf, p. 6)
                 Columns follow $greek-keys, including O before U in both cases. -->
            <greek codes="C01G" letters="ἀἐἠἰὀὐὠῤἈἘἨἸὈ?Ὠ?"/>
            <greek codes="C02G" letters="ἁἑἡἱὁὑὡῥἉἙἩἹὉὙὩῬ"/>
            <greek codes="C03G" letters="ἄἔἤἴὄὔὤ?ἌἜἬἼὌ?Ὤ?"/>
            <greek codes="C04G" letters="ἅἕἥἵὅὕὥ?ἍἝἭἽὍὝὭ?"/>
            <greek codes="C05G" letters="ἂἒἢἲὂὒὢ?ἊἚἪἺὊ?Ὢ?"/>
            <greek codes="C06G" letters="ἃἓἣἳὃὓὣ?ἋἛἫἻὋὛὫ?"/>
            <greek codes="C07G C09G" letters="ἆ?ἦἶ?ὖὦ?Ἆ?ἮἾ??Ὦ?"/>
            <greek codes="C08G C10G" letters="ἇ?ἧἷ?ὗὧ?Ἇ?ἯἿ?ὟὯ?"/>
            <greek codes="C11G" letters="???ϊ?ϋ?????Ϊ?Ϋ??"/>
            <greek codes="C12G" letters="???ΐ?ΰ??????????"/>
            <greek codes="C13G" letters="???ῒ?ῢ??????????"/>
            <greek codes="C14G" letters="άέήίόύώ?ΆΈΉΊΌΎΏ?"/>
            <greek codes="C15G" letters="ὰὲὴὶὸὺὼ?ᾺῈῊῚῸῪῺ?"/>
            <greek codes="C16G" letters="α?ηι?υω?????????" marks="&#x0303;"/>
            <greek codes="C17G" letters="α?ηι?υω?????????" marks="&#x0311;"/>
            <greek codes="C18G" letters="ᾱ??ῑ?ῡ??Ᾱ??Ῑ?Ῡ??" marks="&#x0301;"/>
            <greek codes="C19G" letters="ᾱ??ῑ?ῡ??Ᾱ??Ῑ?Ῡ??" marks="&#x0300;"/>
            <greek codes="C20G" letters="ᾱ??ῑ?ῡ??Ᾱ??Ῑ?Ῡ??"/>
            <greek codes="C22G" letters="?????ῠ??????????"/>

            <!-- 6. Individual glyphs
                 Each rule consumes one source character in one named font.
                 These apply to all styles. No neighboring text is consulted. -->

            <!-- Base-font readings that must not propagate into the accent rows.
                 Old Cyrillic, p. 4. Round Ze (56/122) differs from tailed Zemlya (90/57). -->
            <glyph font="C00ST" from="1" to="˜"/>
            <glyph font="C00ST" from="2" to="჻"/>
            <glyph font="C00ST" from="3" to="⁖"/>
            <glyph font="C00ST" from="4" to="⁘"/>
            <glyph font="C00ST" from="5" to="⸭"/>
            <glyph font="C00ST" from="8" to="З"/>
            <glyph font="C00ST" from="z" to="з"/>
            <glyph font="C00ST" from="›" to="і"/>
            <glyph font="C00ST" from="¥" to="⟨"/>
            <glyph font="C00ST" from="«" to="⟩"/>
            <glyph font="C00ST" from="¬" to="ᲅ"/>
            <glyph font="C00ST" from="&#x00AD;" to="-"/>
            <!-- 49 is spacing. The left-shifted waves at 174 and 182 combine. -->
            <glyph font="C00ST" from="®" to="&#x0303;"/>
            <glyph font="C00ST" from="¯" to="‾"/>
            <glyph font="C00ST" from="±" to="ф"/>
            <glyph font="C00ST" from="µ" to="&#x0483;"/>
            <glyph font="C00ST" from="¶" to="&#x0303;"/>
            <glyph font="C00ST" from="º" to="(sic)"/>
            <glyph font="C00ST" from="¼" to="&#x0487;"/>
            <!-- Round omega, Dzelo and fita. Their C00C counterparts differ. -->
            <glyph font="C00ST" from="Õ" to="Ѻ"/>
            <glyph font="C00ST" from="Ø" to="Ꙃ"/>
            <glyph font="C00ST" from="Û" to="Ѳ"/>
            <!-- PERSJ p. 134 uses C19ST on the opening parenthesis only. -->
            <glyph font="C19ST" from="(" to="("/>
            <!-- PERSJ p. 143 uses historical decimal i (U+0456), distinct from C00ST i (и). -->
            <glyph font="C00ST" from="ı" to="і"/>
            <glyph font="C00ST" from="´" to="&#x0483;"/>
            <glyph font="C00ST" from="ç" to="&#x0308;"/>
            <glyph font="C00ST" from="÷" to="&#x0483;"/>
            <!-- Lowercase fita variants at 191, 242, 251 and 253. -->
            <glyph font="C00ST" from="¿" to="ѳ"/>
            <glyph font="C00ST" from="ò" to="ѳ"/>
            <glyph font="C00ST" from="û" to="ѳ"/>
            <glyph font="C00ST" from="ý" to="ѳ"/>
            <glyph font="C00ST" from="ÿ" to="ѯ"/>

            <!-- Cyrillic and Latin, pp. 1–2. The single guillemets are separate from < and >. -->
            <glyph font="C00C" from="&amp;" to="№"/>
            <glyph font="C00C" from="'" to="‘"/>
            <glyph font="C00C" from="¯" to="‾"/>
            <glyph font="C00C" from="µ" to="&#x030D;"/>
            <glyph font="C00C" from="¸" to="‹"/>
            <glyph font="C00C" from="¹" to="›"/>
            <glyph font="C00C" from="º" to="р&#x0325;"/>
            <glyph font="C00C" from="»" to="р&#x0323;"/>
            <glyph font="C00C" from="ç" to="V"/>
            <glyph font="C00C" from="ÿ" to="ѯ"/>
            <glyph font="C00L" from="¯" to="‾"/>
            <glyph font="C00L" from="µ" to="&#x030D;"/>
            <glyph font="C00L" from="¸" to="‹"/>
            <glyph font="C00L" from="¹" to="›"/>
            <glyph font="C00L" from="È" to="Ŋ"/>
            <glyph font="C00L" from="Ë" to="ˈ"/>
            <glyph font="C00L" from="Ó" to="&gt;"/>
            <glyph font="C00L" from="Ô" to="Ş"/>
            <glyph font="C00L" from="ë" to="ˌ"/>
            <glyph font="C00L" from="ì" to="i&#x032F;"/>
            <glyph font="C00L" from="ó" to="&lt;"/>
            <glyph font="C00L" from="ô" to="ş"/>
            <glyph font="C00L" from="õ" to="ɑ"/>
            <glyph font="C00L" from="ö" to="ɡ"/>
            <glyph font="C00C" from="ı" to="ı"/>
            <glyph font="C03C" from="ı" to="ı"/>
            <glyph font="C00L" from="ı" to="ı"/>
            <glyph font="C02L" from="ı" to="ı"/>
            <glyph font="C10L" from="ı" to="ı"/>
            <!-- Slot 245 uses Latin alpha, distinct from an ordinary italic a. -->
            <glyph font="C01L" from="õ" to="ɑ&#x0300;"/>
            <glyph font="C00R" from="œ" to="«"/>
            <glyph font="C00R" from="Œ" to="»"/>
            <!-- C00 fontovi.pdf p. 2. Slot 186 has a ring below. Slot 187 retains the dot. -->
            <glyph font="C00L" from="º" to="r&#x0325;"/>
            <glyph font="C02L" from="º" to="r&#x0325;&#x0301;"/>
            <!-- The C02 glyphs for these symbols carry an acute as well. -->
            <glyph font="C02C" from="‹" to="~&#x0301;"/>
            <glyph font="C02L" from="Ï" to="\&#x0301;"/>
            <glyph font="C02L" from="ï" to="‿&#x0301;"/>

            <!-- PERSJ vol. I attests these C00L slots in italic. The mapping applies to all styles. -->
            <glyph font="C00L" from="ę" to="ę&#x0303;"/>
            <glyph font="C00L" from="į" to="į&#x0303;"/>
            <glyph font="C00L" from="&#xE001;" to="ę&#x0300;"/>
            <glyph font="C00L" from="&#xE003;" to="ą&#x0303;"/>
            <glyph font="C00L" from="&#xE004;" to="ę&#x0302;"/>
            <glyph font="C00L" from="&#xE005;" to="ė&#x0303;"/>
            <glyph font="C00L" from="&#xE006;" to="ǯ&#x0301;"/>
            <glyph font="C00L" from="&#xE007;" to="ö&#x0300;"/>
            <glyph font="C00L" from="&#xE008;" to="ų&#x0303;"/>
            <!-- Cedilla below, distinct from the ogonek in ę&#x0303;. -->
            <glyph font="C00L" from="&#xE009;" to="e&#x0327;&#x0303;"/>
            <glyph font="C02C" from="›" to="і&#x0301;"/>

            <!-- Greek base font, p. 3. Slot 170 prints three hyphens.
                 Slots 193 and 195 add an acute to the metrical signs at 194 and 196. -->
            <glyph font="C00G" from="ª" to="---"/>
            <glyph font="C00G" from="Á" to="‒&#x0301;"/>
            <glyph font="C00G" from="Ã" to="⏑&#x0301;"/>

            <!-- Greek accent fonts -->
            <glyph font="C01G" from="J" to="ᾠ"/>
            <glyph font="C01G" from="j" to="ς&#x0313;"/>
            <glyph font="C01G" from="ı" to="ı"/>
            <glyph font="C17G" from="r" to="ρ&#x0311;"/>

            <!-- Greek capitals verified in the PERSJ EPUB fonts. C09G U remains unverified. -->
            <glyph font="C01G" from="U" to="Υ&#x0313;"/>
            <glyph font="C03G" from="U" to="Υ&#x0313;&#x0301;"/>
            <glyph font="C07G" from="U" to="Υ&#x0313;&#x0342;"/>
            <glyph font="C12G" from="I" to="Ι&#x0308;&#x0301;"/>
            <glyph font="C16G" from="H" to="Η&#x0303;"/>
            <glyph font="C17G" from="A" to="Α&#x0311;"/>
            <glyph font="C17G" from="H" to="Η&#x0311;"/>
            <glyph font="C17G" from="I" to="Ι&#x0311;"/>
            <glyph font="C17G" from="R" to="Ρ&#x0311;"/>
            <glyph font="C17G" from="U" to="Υ&#x0311;"/>
            <glyph font="C17G" from="W" to="Ω&#x0311;"/>
            <glyph font="C22G" from="U" to="Υ&#x0306;"/>

            <!-- Sparse accent fonts. Decode by script even when the glyphs look alike.
                 In C55C, italic и resembles Latin u, but its capital is И. -->
            <glyph font="C37C" from="e" to="е&#x0323;&#x0302;"/>
            <glyph font="C37C" from="o" to="о&#x0323;&#x0302;"/>
            <glyph font="C37C" from="E" to="Е&#x0323;&#x0302;"/>
            <glyph font="C37C" from="O" to="О&#x0323;&#x0302;"/>
            <glyph font="C37L" from="e" to="e&#x0323;&#x0302;"/>
            <glyph font="C37L" from="o" to="o&#x0323;&#x0302;"/>
            <glyph font="C37L" from="E" to="E&#x0323;&#x0302;"/>
            <glyph font="C37L" from="O" to="O&#x0323;&#x0302;"/>
            <glyph font="C38L" from="e" to="e&#x0323;&#x0311;"/>
            <glyph font="C38L" from="o" to="o&#x0323;&#x0311;"/>
            <glyph font="C38L" from="E" to="E&#x0323;&#x0311;"/>
            <glyph font="C38L" from="O" to="O&#x0323;&#x0311;"/>
            <glyph font="C51C" from="e" to="е&#x0323;&#x0304;"/>
            <glyph font="C51C" from="E" to="Е&#x0323;&#x0304;"/>
            <glyph font="C53C" from="e" to="е&#x0323;&#x0303;"/>
            <glyph font="C53C" from="E" to="Е&#x0323;&#x0303;"/>
            <glyph font="C55C" from="e" to="е&#x0328;&#x0311;"/>
            <glyph font="C55C" from="i" to="и&#x0328;&#x0311;"/>
            <glyph font="C55C" from="E" to="Е&#x0328;&#x0311;"/>
            <glyph font="C55C" from="I" to="И&#x0328;&#x0311;"/>
            <glyph font="C56C" from="e" to="е&#x0328;&#x0304;"/>
            <glyph font="C56C" from="E" to="Е&#x0328;&#x0304;"/>
            <glyph font="C65L" from="e" to="e&#x0307;&#x0301;"/>
            <glyph font="C65L" from="E" to="E&#x0307;&#x0301;"/>
            <glyph font="C66L" from="u" to="u&#x0304;&#x0303;"/>
            <glyph font="C66L" from="U" to="U&#x0304;&#x0303;"/>
            <glyph font="C70L" from="o" to="o&#x0328;&#x030B;"/>
            <glyph font="C70L" from="O" to="O&#x0328;&#x030B;"/>
        </rules>
    </xsl:variable>
    <xsl:variable name="greek-keys" as="xs:string" select="'aehiouwrAEHIOUWR'"/>

    <!-- Expand grouped declarations once. Fonts with only explicit glyphs
         cannot fall through to a general alphabet table. -->
    <xsl:variable name="font-definitions" as="element(definitions)">
        <definitions>
            <xsl:for-each select="$rules/*[@codes]">
                <xsl:variable name="definition" select="."/>
                <xsl:for-each select="tokenize(@codes, ' ')">
                    <font name="{.}" type="{local-name($definition)}">
                        <xsl:copy-of select="$definition/(@marks | @letters)"/>
                    </font>
                </xsl:for-each>
            </xsl:for-each>
            <xsl:for-each select="distinct-values($rules/glyph/@font)">
                <xsl:if test="not(. = tokenize(string-join($rules/*/@codes, ' '), ' '))">
                    <font name="{.}" type="individual"/>
                </xsl:if>
            </xsl:for-each>
        </definitions>
    </xsl:variable>

    <!-- 7. Validate all mappings before writing either output. -->
    <xsl:template name="validate-mappings">
        <xsl:variable name="errors" as="xs:string*">
            <xsl:if test="count($ranges/aliases) ne 1 or not($ranges/range)">
                <xsl:sequence select="'Missing ranges or invalid aliases.'"/>
            </xsl:if>
            <xsl:for-each select="$ranges/*">
                <xsl:variable name="label" select="if (self::aliases) then 'aliases'
                    else concat(@start, '-', @end)"/>
                <xsl:variable name="width" select="if (self::aliases) then 6
                    else if (self::range and @start castable as xs:integer and @end castable as xs:integer)
                    then xs:integer(@end) - xs:integer(@start) + 1 else 0"/>
                <xsl:variable name="columns" select="('source', 'latin', 'cyrillic', 'old-cyrillic', 'greek')"/>
                <xsl:if test="not(deep-equal(for $column in * return local-name($column), $columns))">
                    <xsl:sequence select="concat('Incorrect columns in range ', $label, '.')"/>
                </xsl:if>
                <xsl:if test="$width le 0 or *[string-length(.) ne $width]">
                    <xsl:sequence select="concat('Incorrect width in range ', $label, '.')"/>
                </xsl:if>
                <xsl:if test="self::range and (number(@start) le number(preceding-sibling::range[1]/@end)
                              or number(@start) lt 33 or number(@end) gt 255)">
                    <xsl:sequence select="concat('Invalid slot numbers in range ', $label, '.')"/>
                </xsl:if>
            </xsl:for-each>
            <xsl:for-each select="($source-table, $greek-keys)">
                <xsl:if test="count(distinct-values(string-to-codepoints(.))) ne string-length(.)">
                    <xsl:sequence select="'Duplicate source character.'"/>
                </xsl:if>
            </xsl:for-each>
            <xsl:if test="(some $table in ($cyrillic-table, $latin-table, $old-cyrillic-table, $greek-table)
                            satisfies string-length($table) ne string-length($source-table))
                          or $rules/greek[not(@letters) or string-length(@letters) ne string-length($greek-keys)]">
                <xsl:sequence select="'Unaligned character table.'"/>
            </xsl:if>
            <xsl:if test="$rules/*[not(self::base or self::accent or self::greek or self::glyph)]
                          or $rules/*[not(self::glyph) and not(normalize-space(@codes))]
                          or $font-definitions/font[not(matches(@name, '^C[0-9]{2}([CLRG]|ST)$'))]
                          or count(distinct-values($font-definitions/font/@name)) ne count($font-definitions/font)">
                <xsl:sequence select="'Invalid or duplicate font definition.'"/>
            </xsl:if>
            <xsl:if test="$rules/accent[not(@marks)] or $rules/*[@marks and not(matches(@marks, '^\p{M}+$'))]">
                <xsl:sequence select="'Invalid combining marks.'"/>
            </xsl:if>
            <!-- An exact override may shadow a shared slot, but never another override. -->
            <xsl:for-each-group select="$rules/glyph" group-by="concat(@font, '/', @from)">
                <xsl:if test="count(current-group()) gt 1">
                    <xsl:sequence select="concat('Duplicate glyph ', current-grouping-key(), '.')"/>
                </xsl:if>
                <xsl:if test="not(@font = $font-definitions/font/@name) or string-length(@from) ne 1
                              or not(normalize-space(@to)) or contains(@to, '?') or contains(@to, '&#xFFFD;')">
                    <xsl:sequence select="concat('Invalid glyph ', current-grouping-key(), '.')"/>
                </xsl:if>
            </xsl:for-each-group>
        </xsl:variable>
        <xsl:if test="exists($errors)">
            <xsl:message terminate="yes">
                <xsl:value-of select="('Invalid legacy conversion table.', distinct-values($errors))" separator=" "/>
            </xsl:message>
        </xsl:if>
    </xsl:template>

    <!-- 8. Resolve Word font slots and inherited styles -->
    <!-- Leave shared style definitions intact. Materialize converted fonts on
         successful runs only, so an unresolved sibling can still inherit them. -->
    <xsl:key name="style" match="w:styles/w:style" use="concat(@w:type, ':', @w:styleId)"/>
    <xsl:variable name="styles" select="if ($styles-uri) then doc($styles-uri) else /"/>
    <xsl:variable name="defaults" select="$styles//w:styles/w:docDefaults/w:rPrDefault/w:rPr/w:rFonts"/>
    <xsl:variable name="default-character"
        select="($styles//w:styles/w:style[@w:type='character' and @w:default=('1','true','on')])[1]"/>
    <xsl:variable name="default-paragraph"
        select="($styles//w:styles/w:style[@w:type='paragraph' and @w:default=('1','true','on')])[1]"/>
    <xsl:variable name="slots" select="('ascii','hAnsi','eastAsia','cs')"/>

    <xsl:function name="trans:chain" as="element(w:rFonts)*">
        <xsl:param name="type" as="xs:string"/>
        <xsl:param name="id" as="xs:string?"/>
        <xsl:param name="seen" as="xs:string*"/>
        <xsl:if test="$id and not($id = $seen)">
            <xsl:variable name="style" select="key('style', concat($type, ':', $id), $styles)[1]"/>
            <xsl:sequence select="$style/w:rPr/w:rFonts,
                trans:chain($type, $style/w:basedOn/@w:val, ($seen, $id))"/>
        </xsl:if>
    </xsl:function>

    <xsl:function name="trans:fonts" as="element(f)*">
        <xsl:param name="run" as="element(w:r)"/>
        <xsl:variable name="paragraph" select="$run/ancestor::w:p[1]"/>
        <xsl:variable name="cascade" select="(
            $run/w:rPr/w:rFonts,
            trans:chain('character', $run/w:rPr/w:rStyle/@w:val, ()),
            trans:chain('character', $default-character/@w:styleId, ()),
            trans:chain('paragraph', $paragraph/w:pPr/w:pStyle/@w:val, ()),
            trans:chain('paragraph', $default-paragraph/@w:styleId, ()),
            $defaults)"/>
        <xsl:for-each select="$slots">
            <xsl:variable name="slot" select="."/>
            <xsl:variable name="theme" select="if (.='cs') then 'cstheme' else concat(.,'Theme')"/>
            <xsl:variable name="layer" select="$cascade[@w:*[local-name()=($slot,$theme)]][1]"/>
            <xsl:variable name="attribute" select="($layer/@w:*[local-name()=$theme],
                                               $layer/@w:*[local-name()=$slot])[1]"/>
            <xsl:if test="$attribute">
                <xsl:variable name="font-name" select="string($attribute)"/>
                <xsl:variable name="style" select="$layer/ancestor::w:style[1]"/>
                <f slot="{$slot}" name="{$font-name}" origin="{if ($style) then
                    concat($style/@w:type, ':', $style/@w:styleId)
                    else if ($layer/ancestor::w:docDefaults) then 'defaults' else 'direct'}">
                    <xsl:if test="matches($font-name, '^C[0-9]')">
                        <xsl:attribute name="legacy">yes</xsl:attribute>
                    </xsl:if>
                    <xsl:if test="$font-definitions/font[@name = $font-name]">
                        <xsl:attribute name="target" select="if (ends-with($font-name,'ST')) then $old-cyrillic-font else $main-font"/>
                    </xsl:if>
                </f>
            </xsl:if>
        </xsl:for-each>
    </xsl:function>

    <xsl:function name="trans:slot" as="xs:string">
        <xsl:param name="codepoint" as="xs:integer"/>
        <xsl:param name="complex-script" as="xs:boolean"/>
        <xsl:sequence select="if ($complex-script) then 'cs'
            else if ($codepoint lt 128) then 'ascii'
            else if (($codepoint ge 1424 and $codepoint le 2303) or ($codepoint ge 64336 and $codepoint le 65279)) then 'cs'
            else if (($codepoint ge 11904 and $codepoint le 40959) or ($codepoint ge 44032 and $codepoint le 55203)
                  or ($codepoint ge 65280 and $codepoint le 65519)) then 'eastAsia'
            else 'hAnsi'"/>
    </xsl:function>

    <!-- 9. Decode one source character at a time. An empty result puts the
         entire run into review. A verified glyph can yield several code points. -->
    <xsl:function name="trans:lookup" as="xs:string?">
        <xsl:param name="keys" as="xs:string"/>
        <xsl:param name="values" as="xs:string"/>
        <xsl:param name="char" as="xs:string"/>
        <xsl:if test="contains($keys, $char)">
            <xsl:variable name="value"
                select="substring($values, string-length(substring-before($keys, $char)) + 1, 1)"/>
            <xsl:sequence select="$value[. != '' and (. != '?' or $char = '?')]"/>
        </xsl:if>
    </xsl:function>

    <xsl:function name="trans:decode" as="xs:string?">
        <xsl:param name="font" as="element(font)"/>
        <xsl:param name="char" as="xs:string"/>
        <xsl:variable name="font-code" select="$font/@name"/>
        <xsl:variable name="override" select="$rules/glyph[@font = $font-code and @from = $char]"/>
        <xsl:choose>
            <xsl:when test="$override">
                <xsl:sequence select="string($override/@to)"/>
            </xsl:when>
            <xsl:when test="matches($char, '[\s\p{Z}\p{M}]')">
                <xsl:sequence select="$char"/>
            </xsl:when>
            <!-- Punctuation surrounding an accented glyph is not accented. -->
            <xsl:when test="$font/@type != 'base' and matches($char, '[.,:;!?()*–—/''&quot;‘’“”\-]')">
                <xsl:sequence select="$char"/>
            </xsl:when>
            <xsl:when test="$font/@type = 'individual'"/>
            <xsl:when test="$font/@type = 'greek'">
                <xsl:variable name="letter" select="trans:lookup($greek-keys, $font/@letters, $char)"/>
                <xsl:sequence select="if ($letter) then concat($letter, $font/@marks) else ()"/>
            </xsl:when>
            <!-- C00L p. 2 repeats the filler glyph at 190, 221 and 253.
                 Keep these unresolved without changing other fonts using the Latin rows. -->
            <xsl:when test="$font-code = 'C00L' and contains('¾Ýý', $char)"/>
            <xsl:otherwise>
                <xsl:variable name="table" select="if ($font-code = 'C00G') then $greek-table
                    else if (ends-with($font-code, 'L')) then $latin-table
                    else if (ends-with($font-code, 'ST')) then $old-cyrillic-table else $cyrillic-table"/>
                <xsl:variable name="base" select="trans:lookup($source-table, $table, $char)"/>
                <xsl:sequence select="if (not($base)) then ()
                    else if ($font/@marks and matches($base, '\p{L}')) then concat($base, $font/@marks)
                    else $base"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>

    <!-- 10. Plan conversions in document order and report unresolved runs.
         The trace and the Word output use the same per-character results. -->
    <xsl:template name="inspect">
        <xsl:param name="fonts" as="element(f)*"/>
        <xsl:variable name="complex-script" select="exists(../w:rPr/*[self::w:cs or self::w:rtl]
            [not(@w:val=('0','false','off'))])"/>
        <xsl:variable name="characters" as="element(c)*">
            <xsl:for-each select="string-to-codepoints(.)">
                <xsl:variable name="slot" select="trans:slot(., $complex-script)"/>
                <xsl:variable name="char" select="codepoints-to-string(.)"/>
                <xsl:variable name="font" select="($fonts[@slot=$slot],
                    $fonts[$slot=('ascii','hAnsi') and @slot=('ascii','hAnsi')])[1]"/>
                <xsl:variable name="rule" select="$font-definitions/font[@name=$font/@name]"/>
                <xsl:variable name="value" select="if (not($font/@legacy)) then $char
                    else if ($rule) then trans:decode($rule, $char) else ()"/>
                <c slot="{$font/@slot}" in="{$char}" out="{$value}"
                    rule="{if (not($font/@legacy)) then 'ordinary'
                      else if (not($rule)) then 'unknown-font'
                      else if (not($value)) then 'unknown-glyph'
                      else if ($rules/glyph[@font=$font/@name and @from=$char]) then 'glyph'
                      else $rule/@type}"/>
            </xsl:for-each>
        </xsl:variable>
        <t element="{local-name()}">
            <xsl:if test="not(ancestor-or-self::*[@xml:space][1]/@xml:space='preserve')
                and $fonts[@slot='ascii']/@name=('C00C','C00R') and matches(., '\n\s+')">
                <xsl:attribute name="normalize">yes</xsl:attribute>
            </xsl:if>
            <xsl:for-each-group select="$characters" group-adjacent="concat(@slot,':',@rule)">
                <span slot="{@slot}" rule="{@rule}" in="{string-join(current-group()/@in, '')}"
                    out="{string-join(current-group()/@out, '')}"/>
            </xsl:for-each-group>
        </t>
    </xsl:template>

    <xsl:function name="trans:text" as="xs:string">
        <xsl:param name="text-plan" as="element(t)"/>
        <xsl:variable name="value" select="string-join($text-plan/span/@out, '')"/>
        <xsl:sequence select="if ($text-plan/@normalize) then replace($value, '\n\s+', ' ') else $value"/>
    </xsl:function>

    <xsl:key name="by-run" match="run" use="@id"/>
    <xsl:variable name="plan" as="document-node()">
        <xsl:document>
            <report source-sha256="{$source-sha256}" converter-revision="{$converter-revision}" part="{$part-name}">
                <xsl:for-each select="//w:r">
                    <xsl:variable name="fonts" select="trans:fonts(.)"/>
                    <!-- Symbol codes have their own font. Field instructions are not prose.
                         Keep the entire run intact if it needs either kind of review. -->
                    <xsl:variable name="issues" as="element(issue)*">
                        <xsl:for-each select="w:sym[matches(@w:font, '^C[0-9]')]">
                            <issue element="sym" rule="unknown-symbol" font="{@w:font}" in="{@w:char}"/>
                        </xsl:for-each>
                        <xsl:if test="$fonts/@legacy">
                            <xsl:for-each select="w:instrText | w:delInstrText">
                                <issue element="{local-name()}" rule="unknown-field"
                                    font="{string-join(distinct-values($fonts[@legacy]/@name), ' ')}" in="{.}"/>
                            </xsl:for-each>
                        </xsl:if>
                    </xsl:variable>
                    <xsl:variable name="texts" as="element(t)*">
                        <xsl:if test="$fonts/@legacy or $issues">
                            <xsl:for-each select="w:t | w:delText">
                                <xsl:call-template name="inspect">
                                    <xsl:with-param name="fonts" select="$fonts"/>
                                </xsl:call-template>
                            </xsl:for-each>
                        </xsl:if>
                    </xsl:variable>
                    <run id="{generate-id()}" index="{position()}" status="{
                        if ($issues or $texts/span[starts-with(@rule,'unknown-')]) then 'unresolved'
                        else if ($fonts/@legacy) then 'converted'
                        else 'ordinary'}">
                        <xsl:sequence select="$fonts, $issues, $texts"/>
                    </run>
                </xsl:for-each>
            </report>
        </xsl:document>
    </xsl:variable>

    <xsl:template match="/">
        <xsl:call-template name="validate-mappings"/>
        <xsl:if test="$report-uri">
            <xsl:result-document href="{$report-uri}">
                <xsl:apply-templates select="$plan/report" mode="report"/>
            </xsl:result-document>
        </xsl:if>
        <xsl:variable name="issues" select="$plan/report/run[@status='unresolved']"/>
        <xsl:if test="$issues">
            <xsl:message terminate="{if ($strict) then 'yes' else 'no'}">
                <xsl:value-of select="concat(count($issues), ' unresolved legacy run(s) in ', $part-name,
                    '. First run: ', $issues[1]/@index, '. ',
                    if ($strict) then 'Conversion blocked.' else 'Original text and formatting retained.')"/>
            </xsl:message>
        </xsl:if>
        <xsl:apply-templates/>
    </xsl:template>

    <!-- A blocked run is all-or-nothing. Its trace must also show the
         preserved input, including any otherwise convertible prefixes. -->
    <xsl:template match="*" mode="report">
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:apply-templates select="*" mode="report"/>
        </xsl:copy>
    </xsl:template>

    <xsl:template match="run[@status='unresolved']/t/span" mode="report">
        <xsl:copy>
            <xsl:copy-of select="@* except @out"/>
            <xsl:attribute name="out" select="@in"/>
        </xsl:copy>
    </xsl:template>

    <!-- 11. Rewrite only converted runs. Preserve other content and markup. -->
    <xsl:template match="w:r">
        <xsl:variable name="record" select="key('by-run', generate-id(), $plan)"/>
        <xsl:variable name="conversion" select="$record[@status='converted' and f/@target]"/>
        <xsl:variable name="fonts" as="element(w:rFonts)?">
            <xsl:if test="$conversion">
                <w:rFonts>
                    <xsl:copy-of select="w:rPr/w:rFonts/@* except w:rPr/w:rFonts/@w:*[local-name()=$conversion/f[@target]/@slot]"/>
                    <xsl:for-each select="$conversion/f[@target]">
                        <xsl:attribute name="w:{@slot}" select="@target"/>
                    </xsl:for-each>
                    <xsl:copy-of select="w:rPr/w:rFonts/node()"/>
                </w:rFonts>
            </xsl:if>
        </xsl:variable>
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:if test="$fonts and not(w:rPr)">
                <w:rPr><xsl:sequence select="$fonts"/></w:rPr>
            </xsl:if>
            <!-- Text boxes can contain independent nested runs. -->
            <xsl:apply-templates select="node()">
                <xsl:with-param name="conversion" select="$conversion"/>
                <xsl:with-param name="fonts" select="$fonts"/>
            </xsl:apply-templates>
        </xsl:copy>
    </xsl:template>

    <xsl:template match="w:r/w:rPr">
        <xsl:param name="fonts" as="element(w:rFonts)?"/>
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:if test="not(w:rStyle or w:rFonts)">
                <xsl:sequence select="$fonts"/>
            </xsl:if>
            <xsl:for-each select="node()">
                <xsl:choose>
                    <xsl:when test="self::w:rFonts and $fonts">
                        <xsl:sequence select="$fonts"/>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:copy-of select="."/>
                        <xsl:if test="self::w:rStyle and not(../w:rFonts)">
                            <xsl:sequence select="$fonts"/>
                        </xsl:if>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:for-each>
        </xsl:copy>
    </xsl:template>

    <xsl:template match="w:r/w:t | w:r/w:delText">
        <xsl:param name="conversion" as="element(run)?" select="()"/>
        <xsl:variable name="text-index"
            select="count(preceding-sibling::*[self::w:t or self::w:delText]) + 1"/>
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:choose>
                <xsl:when test="$conversion"><xsl:value-of select="trans:text($conversion/t[$text-index])"/></xsl:when>
                <xsl:otherwise><xsl:copy-of select="node()"/></xsl:otherwise>
            </xsl:choose>
        </xsl:copy>
    </xsl:template>

    <xsl:template match="node()|@*">
        <xsl:copy>
            <xsl:apply-templates select="node()|@*"/>
        </xsl:copy>
    </xsl:template>
</xsl:stylesheet>
