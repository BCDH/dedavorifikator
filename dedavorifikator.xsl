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
    <xsl:param name="old-cyrillic-font" as="xs:string" select="'Monomakh'"/>

    <!-- 3. Base readings by legacy slot. Source keys are single characters.
         Each output token is a complete Unicode sequence, not a code point.
         unassigned: no glyph in the base fonts; unidentified: printed but unread;
         context-dependent: no default without a face or family rule (section 9).
         The literal question mark is punctuation, never a placeholder. -->
    <xsl:variable name="ranges" as="element(ranges)">
        <ranges>
            <!-- PERSJ p. 143 confirms ST decimal i. The two middle-dot
                 inputs share an outline and width throughout the regular series. -->
            <aliases>
                <source>гвЊбпЉı∙</source>
                <latin>ъ ь “ ł ѣ ] ı ·</latin>
                <cyrillic>ъ ь “ ы ѣ ] ı ·</cyrillic>
                <old-cyrillic>ъ ь “ ы ѣ ] і Н</old-cyrillic>
                <greek>ъ ь “ ы ѣ ] ı ·</greek>
            </aliases>
            <range start="33" end="47">
                <source>!"#$%&amp;'()*+,-./</source>
                <latin>! “ # $ % &amp; ‘ ( ) * + , - . /</latin>
                <cyrillic>! “ # $ % &amp; ' ( ) * + , - . /</cyrillic>
                <old-cyrillic>! “ ≠ × % № ‘ ( ) * + , - . /</old-cyrillic>
                <greek>! “ # $ % ϝ ‘ ( ) * + , - . /</greek>
            </range>
            <range start="48" end="63">
                <source>0123456789:;&lt;=&gt;?</source>
                <latin>0 1 2 3 4 5 6 7 8 9 : ; &lt; = &gt; ?</latin>
                <cyrillic>0 1 2 3 4 5 6 7 8 9 : ; &lt; = &gt; ?</cyrillic>
                <old-cyrillic>· ˜ ჻ ⁖ ⁘ ⸭ є ѥ З ꙁ : ; &lt; = &gt; ?</old-cyrillic>
                <greek>0 1 2 3 4 5 6 7 8 9 : ; &lt; = &gt; ?</greek>
            </range>
            <range start="64" end="79">
                <source>@ABCDEFGHIJKLMNO</source>
                <latin>Ž A B C D E F G H I J K L M N O</latin>
                <cyrillic>Ж А Б Ц Д Е Ф Г Х И Ј К Л М Н О</cyrillic>
                <old-cyrillic>Ж А Б Ц Д Е Ф Г Х И Ї К Л М Н О</old-cyrillic>
                <greek>¨ Α Β Χ Δ Ε Φ Γ Η Ι ῳ Κ Λ Μ Ν Ο</greek>
            </range>
            <range start="80" end="95">
                <source>PQRSTUVWXYZ[\]^_</source>
                <latin>P Q R S T U V W X Y Z Š Đ Ć Č _</latin>
                <cyrillic>П Љ Р С Т У В Њ Џ Џ З Ш Ђ Ћ Ч _</cyrillic>
                <old-cyrillic>П Љ Р С Т У В Њ Џ Ъ Ꙁ Ш Ђ Ћ Ч _</old-cyrillic>
                <greek>Π Θ Ρ Σ Τ Υ ῃ Ω Ξ Ψ Ζ [ &#x1FEF; ] &#x0311; _</greek>
            </range>
            <range start="96" end="111">
                <source>`abcdefghijklmno</source>
                <latin>ž a b c d e f g h i j k l m n o</latin>
                <cyrillic>ж а б ц д е ф г х и ј к л м н о</cyrillic>
                <old-cyrillic>ж а б ц д е ф г х и ї к л м н о</old-cyrillic>
                <greek>῾ α β χ δ ε φ γ η ι ς κ λ μ ν ο</greek>
            </range>
            <range start="112" end="126">
                <source>pqrstuvwxyz{|}~</source>
                <latin>p q r s t u v w x y z š đ ć č</latin>
                <cyrillic>п љ р с т у в њ џ џ з ш ђ ћ ч</cyrillic>
                <old-cyrillic>п љ р с т у в њ џ ъ з ш ђ ћ ч</old-cyrillic>
                <greek>π θ ρ σ τ υ ᾳ ω ξ ψ ζ { | } ~</greek>
            </range>
            <range start="130" end="140">
                <source>‚ƒ„…†‡ˆ‰Š‹Œ</source>
                <latin>‚ ƒ „ … † § ˆ [ ] ~ “</latin>
                <cyrillic>‚ ƒ „ … † § ˆ [ ] ~ “</cyrillic>
                <old-cyrillic>‚ ꙿ „ … † § ˆ [ ] ~ “</old-cyrillic>
                <greek>‚ ƒ „ … † § ˆ [ ] ~ “</greek>
            </range>
            <range start="145" end="156">
                <source>‘’“”•–—˜™š›œ</source>
                <latin>‘ ’ “ ” • – — ˜ ™ £ × „</latin>
                <cyrillic>‘ ’ “ ” • – — ˜ ™ і ı „</cyrillic>
                <old-cyrillic>‘ ’ “ ” • – — ˜ ™ і і „</old-cyrillic>
                <greek>‘ ’ “ ” • – — ˜ ™ ι ι „</greek>
            </range>
            <range start="159" end="159">
                <source>Ÿ</source>
                <latin>ß</latin>
                <cyrillic>unidentified</cyrillic>
                <old-cyrillic>Ѯ</old-cyrillic>
                <greek>ϕ</greek>
            </range>
            <range start="161" end="167">
                <source>¡¢£¤¥¦§</source>
                <latin>← → ↑ ↓ { ¦ C</latin>
                <cyrillic>← → Ґ ґ { ¦ C</cyrillic>
                <old-cyrillic>Ч ч unidentified unidentified ⟨ ¦ C</old-cyrillic>
                <greek>← → ↓ ↑ { ¦ C</greek>
            </range>
            <range start="169" end="179">
                <source>©ª«¬&#x00AD;®¯°±²³</source>
                <latin>¿ † } ¬ - D ‾ | ‿ ‿ ǯ</latin>
                <cyrillic>Ѿ ѿ } ¬ - D ‾ | ‿ ‿ ǯ</cyrillic>
                <old-cyrillic>Ѿ ѿ ⟩ ᲅ context-dependent &#x0303; ‾ | ф unidentified unidentified</old-cyrillic>
                <greek>ῼ --- } ¬ - unassigned ‾ | unassigned unassigned unassigned</greek>
            </range>
            <range start="180" end="189">
                <source>´µ¶·¸¹º»¼½</source>
                <latin>Ʒ ' X · ‹ › r̥ ṛ « »</latin>
                <cyrillic>Ʒ ' X · ‹ › р̥ р̣ « »</cyrillic>
                <old-cyrillic>&#x0483; &#x0483; &#x0303; Н Ҥ ҥ (sic) ҂ &#x0487; ъ</old-cyrillic>
                <greek>unassigned unassigned · · ‹ › context-dependent context-dependent context-dependent context-dependent</greek>
            </range>
            <range start="190" end="207">
                <source>¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏ</source>
                <latin>unassigned ˚ D Ł Ь Ъ Ø Æ Œ I Ŋ ɱ unidentified ' ð Ő ϑ \</latin>
                <cyrillic>. ˚ Я Ы Ь Ъ Ю Э Щ І Й Ѫ Ѧ Ꙗ Ѩ Ѥ Ѭ Ѣ</cyrillic>
                <old-cyrillic>ы ѳ Я Ы Ь Ъ Ю Э Щ І Й Ѫ Ѧ Ꙗ Ѩ Ѥ Ѭ Ѣ</old-cyrillic>
                <greek>unassigned context-dependent ⏓ ‒&#x0301; ‒ ⏑&#x0301; ⏑ | ‖ ῝ ῍ ῎ ῞ ῏ ῟ ΅ ῾ &#x1FFD;</greek>
            </range>
            <range start="208" end="220">
                <source>ÐÑÒÓÔÕÖ×ØÙÚÛÜ</source>
                <latin>unassigned Ț Ű &gt; Ş ʌ ʒ × ɔ ʃ ʔ Ɵ Ç</latin>
                <cyrillic>unassigned Ѡ Ї Є Ꙋ Ѳ Ѕ × т Ѱ Щ Ѻ Ѵ</cyrillic>
                <old-cyrillic>unassigned Ѡ Ї Є Ꙋ Ѻ Ѕ × Ꙃ Ѱ Щ Ѳ Ѵ</old-cyrillic>
                <greek>⇔ ⇐ ⇑ ⇒ ⇓ ϒ ± × ≤ ≥ × ∝ ∂</greek>
            </range>
            <range start="221" end="239">
                <source>ÝÞßàáâãäåæçèéêëìíîï</source>
                <latin>unassigned € L d ł ь ъ ø æ œ V ŋ ſ ə ‚ i̯ ő ż ‿</latin>
                <cyrillic>Ё € L я ы ь ъ ю э щ V й ѫ ѧ ꙗ ѩ ѥ ѭ ѣ</cyrillic>
                <old-cyrillic>ꙑ ы unidentified я ы ь ъ ю э щ &#x0308; й ѫ ѧ ꙗ ѩ ѥ ѭ ѣ</old-cyrillic>
                <greek>Ϲ unassigned ÷ ↙ ϡ ϝ ϛ Ϙ unidentified ※ ϑ ϶ ∀ ≅ ∴ ⊥ ≈ ≠ ≡</greek>
            </range>
            <range start="241" end="253">
                <source>ñòóôõö÷øùúûüý</source>
                <latin>ț ű &lt; ş ɑ ɡ ÷ ļ ņ ŗ ĭ ç unassigned</latin>
                <cyrillic>ѡ ї є ꙋ ѳ ѕ ÷ п ѱ щ ѻ ѵ ё</cyrillic>
                <old-cyrillic>ѡ ѳ є ꙋ ѻ ѕ &#x0483; ꙃ ѱ щ ѳ ѵ ѳ</old-cyrillic>
                <greek>∅ ⊕ ⊗ ∇ ⟨ ⟩ ÷ ♣ ♦ ♥ ♠ ↔ ϲ</greek>
            </range>
            <range start="255" end="255">
                <source>ÿ</source>
                <latin>ÿ</latin>
                <cyrillic>ѯ</cyrillic>
                <old-cyrillic>ѯ</old-cyrillic>
                <greek>unassigned</greek>
            </range>
        </ranges>
    </xsl:variable>

    <xsl:variable name="source-table" as="xs:string" select="string-join($ranges/*/source, '')"/>
    <xsl:variable name="latin-table" select="tokenize(string-join($ranges/*/latin, ' '), '\s+')"/>
    <xsl:variable name="cyrillic-table" select="tokenize(string-join($ranges/*/cyrillic, ' '), '\s+')"/>
    <xsl:variable name="old-cyrillic-table" select="tokenize(string-join($ranges/*/old-cyrillic, ' '), '\s+')"/>
    <xsl:variable name="greek-table" select="tokenize(string-join($ranges/*/greek, ' '), '\s+')"/>
    <xsl:variable name="special" select="('unassigned', 'unidentified', 'context-dependent')"/>

    <xsl:variable name="rules" as="element(rules)">
        <rules>
            <base codes="C00L C00C C00R C00ST C00G"/>

            <!-- 4. Accent fonts (C00 fontovi.pdf, pp. 5–6).
                 Section 9 handles slots that already have a lower mark.
                 Optional spacing is the independent sign at slot 190, not
                 derived from marks. Greek 17 and 22 both print a breve there. -->
            <accent codes="C01ST" marks="&#x0303;"/>           <!-- tilde -->
            <accent codes="C02ST" marks="&#x0313;"/>           <!-- comma above -->
            <accent codes="C03ST" marks="&#x030F;"/>           <!-- double grave -->
            <accent codes="C04ST" marks="&#x0311;"/>           <!-- inverted breve -->
            <accent codes="C05ST" marks="&#x0314;"/>           <!-- reversed comma above -->
            <accent codes="C06ST" marks="&#x0300;"/>           <!-- grave -->
            <accent codes="C07ST" marks="&#x0301;"/>           <!-- acute -->
            <accent codes="C08ST" marks="&#x0313;&#x0301;"/>   <!-- comma above + acute -->
            <accent codes="C09ST" marks="&#x0483;"/>           <!-- titlo -->
            <alphabet codes="C10ST" marks="&#x0313;&#x0300;"/> <!-- comma above + grave -->
            <accent codes="C01C C01L" marks="&#x0300;" spacing="ˋ"/>       <!-- grave -->
            <accent codes="C02C C02L" marks="&#x0301;" spacing="ˊ"/>       <!-- acute -->
            <accent codes="C03C C03L" marks="&#x030F;" spacing="˵"/>       <!-- double grave -->
            <accent codes="C04C C04L" marks="&#x0311;"/>       <!-- inverted breve -->
            <accent codes="C05C C05L" marks="&#x0304;" spacing="¯"/>       <!-- macron -->
            <accent codes="C06C C06L" marks="&#x030C;" spacing="ˇ"/>       <!-- caron -->
            <accent codes="C07C C07L" marks="&#x030D;"/>       <!-- vertical line above -->
            <accent codes="C08C C08L" marks="&#x0302;" spacing="ˆ"/>       <!-- circumflex -->
            <accent codes="C09C C09L" marks="&#x0306;" spacing="˘"/>       <!-- breve -->
            <accent codes="C10C C10L" marks="&#x0307;" spacing="˙"/>       <!-- dot above -->
            <accent codes="C11C C11L" marks="&#x0323;"/>       <!-- dot below -->
            <accent codes="C12C C12L" marks="&#x0308;" spacing="¨"/>       <!-- diaeresis -->
            <accent codes="C13C C13L" marks="&#x032F;"/>       <!-- inverted breve below -->
            <accent codes="C14C C14L" marks="&#x0303;" spacing="˜"/>       <!-- tilde -->
            <accent codes="C15C C15L" marks="&#x0325;"/>       <!-- ring below -->
            <accent codes="C16C C16L" marks="&#x0327;" spacing="¸"/>       <!-- cedilla -->
            <accent codes="C17C C17L" marks="&#x0328;" spacing="˛"/>       <!-- ogonek -->
            <accent codes="C18C C18L" marks="&#x030A;" spacing="˚"/>       <!-- ring above -->
            <accent codes="C19C C19L" marks="&#x0304;&#x0301;" spacing="¯&#x0301;"/><!-- macron + acute -->
            <accent codes="C20C C20L" marks="&#x0304;&#x0300;" spacing="¯&#x0300;"/><!-- macron + grave -->
            <accent codes="C21C C21L" marks="&#x032E;"/>       <!-- breve below -->
            <accent codes="C22C C22L" marks="&#x0323;&#x0301;"/><!-- dot below + acute -->
            <accent codes="C23C C23L" marks="&#x0325;&#x0301;"/><!-- ring below + acute -->
            <accent codes="C24C C24L" marks="&#x0328;&#x0301;"/><!-- ogonek + acute -->
            <accent codes="C25C C25L" marks="&#x032C;"/>       <!-- caron below -->
            <accent codes="C26C C26L" marks="&#x0308;&#x0301;" spacing="¨&#x0301;"/><!-- diaeresis + acute -->
            <accent codes="C28C C28L" marks="&#x0304;&#x0306;" spacing="¯&#x0306;"/><!-- macron + breve -->
            <accent codes="C29C C29L" marks="&#x0327;&#x0301;"/><!-- cedilla + acute -->
            <accent codes="C30C C30L" marks="&#x0323;&#x030D;"/><!-- dot below + vertical line above -->
            <accent codes="C31C C31L" marks="&#x0304;&#x0304;" spacing="¯&#x0304;"/><!-- macron + macron -->
            <accent codes="C32C C32L" marks="&#x030B;" spacing="˝"/>       <!-- double acute -->
            <accent codes="C33C C33L" marks="&#x0313;&#x0301;"/><!-- comma above + acute -->
            <accent codes="C34C C34L" marks="&#x0307;&#x0303;"/><!-- dot above + tilde -->

            <!-- Additional accent families verified against Davor's TrueType faces. -->
            <alphabet codes="C27C C27L" marks="&#x035B;"/>           <!-- zigzag -->
            <alphabet codes="C35C C35L" marks="&#x0306;&#x0301;"/>   <!-- breve + acute -->
            <alphabet codes="C36C C36L" marks="&#x0311;&#x0301;"/>
            <alphabet codes="C37C C37L" marks="&#x0323;&#x0302;"/>
            <alphabet codes="C38C C38L C52C" marks="&#x0323;&#x0311;"/>
            <alphabet codes="C39C C39L" marks="&#x030A;&#x0303;"/>
            <alphabet codes="C40C C40L" marks="&#x0308;&#x0301;"/>
            <alphabet codes="C41C" marks="&#x0304;&#x030C;"/>
            <alphabet codes="C43C" marks="&#x0323;&#x030F;"/>
            <alphabet codes="C44C" marks="&#x0323;&#x0300;"/>
            <alphabet codes="C45C" marks="&#x0303;&#x0300;"/>
            <alphabet codes="C46C" marks="&#x0325;&#x0300;"/>
            <alphabet codes="C47C" marks="&#x0325;&#x030F;"/>
            <alphabet codes="C48C" marks="&#x0325;&#x0311;"/>
            <alphabet codes="C49C C68L" marks="&#x0325;&#x0304;"/>
            <alphabet codes="C50C" marks="&#x0328;&#x0300;"/>
            <alphabet codes="C51C" marks="&#x0323;&#x0304;"/>
            <alphabet codes="C53C" marks="&#x0323;&#x0303;"/>
            <alphabet codes="C54C" marks="&#x0328;&#x030F;"/>
            <alphabet codes="C55C" marks="&#x0328;&#x0311;"/>
            <alphabet codes="C56C" marks="&#x0328;&#x0304;"/>
            <alphabet codes="C57L" marks="&#x0325;&#x0303;"/>
            <alphabet codes="C58C" marks="&#x0324;"/>                 <!-- diaeresis below -->
            <alphabet codes="C59C" marks="&#x0324;&#x0300;"/>
            <alphabet codes="C60C" marks="&#x0324;&#x030F;"/>
            <alphabet codes="C61C" marks="&#x0324;&#x0304;"/>
            <alphabet codes="C62C" marks="&#x0324;&#x0311;"/>
            <alphabet codes="C63C" marks="&#x0328;&#x0302;"/>
            <alphabet codes="C65L" marks="&#x0307;&#x0301;"/>
            <alphabet codes="C66L" marks="&#x0304;&#x0303;"/>
            <alphabet codes="C67L" marks="&#x0325;&#x0304;&#x0306;"/>
            <alphabet codes="C69L" marks="&#x0311;&#x0300;"/>
            <alphabet codes="C70L" marks="&#x0328;&#x030B;"/>
            <alphabet codes="C71L" marks="&#x030C;&#x030B;"/>
            <alphabet codes="C72L" marks="&#x0330;"/>                 <!-- tilde below -->
            <alphabet codes="C73C" marks="&#x0327;&#x0304;"/>
            <alphabet codes="C74C" marks="&#x0324;&#x0301;"/>
            <alphabet codes="C75C" marks="&#x0324;&#x0303;"/>
            <alphabet codes="C76C" marks="&#x0323;&#x0306;"/>
            <alphabet codes="C77C" marks="&#x0302;&#x0300;"/>
            <alphabet codes="C78C" marks="&#x0302;&#x0301;"/>
            <alphabet codes="C79C" marks="&#x0325;&#x030D;"/>

            <!-- 5. Greek accent fonts (printed chart p. 6 and supplied faces).
                 Apply to the Greek alphabet, including v/V/J with iota subscript.
                 The two shapes of perispomeni have the same Greek reading. -->
            <greek codes="C01G" marks="&#x0313;" spacing="&#x1FBF;"/>
            <greek codes="C02G" marks="&#x0314;" spacing="&#x1FFE;"/>
            <greek codes="C03G" marks="&#x0313;&#x0301;" spacing="&#x1FCE;"/>
            <greek codes="C04G" marks="&#x0314;&#x0301;" spacing="&#x1FDE;"/>
            <greek codes="C05G" marks="&#x0313;&#x0300;" spacing="&#x1FCD;"/>
            <greek codes="C06G" marks="&#x0314;&#x0300;" spacing="&#x1FDD;"/>
            <greek codes="C07G C09G" marks="&#x0313;&#x0342;" spacing="&#x1FCF;"/>
            <greek codes="C08G C10G" marks="&#x0314;&#x0342;" spacing="&#x1FDF;"/>
            <greek codes="C11G" marks="&#x0308;" spacing="¨"/>
            <greek codes="C12G" marks="&#x0308;&#x0301;" spacing="&#x0385;"/>
            <greek codes="C13G" marks="&#x0308;&#x0300;" spacing="&#x1FED;"/>
            <greek codes="C14G" marks="&#x0301;" spacing="&#x1FFD;"/>
            <greek codes="C15G" marks="&#x0300;" spacing="&#x1FEF;"/>
            <greek codes="C16G" marks="&#x0303;" spacing="˜"/>
            <greek codes="C17G" marks="&#x0311;" spacing="˘"/>
            <greek codes="C18G" marks="&#x0304;&#x0301;" spacing="¯&#x0301;"/>
            <greek codes="C19G" marks="&#x0304;&#x0300;" spacing="¯&#x0300;"/>
            <greek codes="C20G" marks="&#x0304;" spacing="¯"/>
            <greek codes="C21G" marks="&#x0323;"/>
            <greek codes="C22G" marks="&#x0306;" spacing="˘"/>
            <greek codes="C23G" marks="&#x0325;"/>

            <!-- Restricted symbol sets. Only the listed keys can use a shared
                 table; no alphabet or diacritics are inferred for these fonts. -->
            <symbols codes="C42C C64C" table="C" keys="!#,-¥«¬&#x00AD;µ¸¹¼½ÞıŒœŠˆˇ‘‚“”„…‰™"/>
            <symbols codes="C24G" table="G"
                keys="!#$%&amp;()*+,-./0123456789:;&lt;=&gt;?@[\]^_`{{|}}~¡¢£¤¥¦§ª«¬&#x00AD;¯°¶·¸¹º»¼½¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÖ×ØÙÚÛÜßàæéêëìíîïñòóô÷øùúûüıŒœŠƒˆˇ˘˙˚˛˜–—‘‚“”„†‡•…‰‹™∙"/>
            <symbols codes="C00SM" table="ST" keys="*¯ˇ˘˙˚˛"/>
            <symbols codes="C00Sdod" table="ST" keys="!&quot;%&amp;()*+,-./_®¯ŒœŠƒˆˇ˘˙˚˛˜–—‘“”„‡•…‹™"/>
            <symbols codes="C00gla" table="C" keys="!()+,-./:;&lt;=&gt;?0"/>
            <symbols codes="C00heb" table="C" keys="0123456789"/>

            <!-- 6. Exact exceptions. Preserve the printed chart's soft hyphen
                 reading only in C00ST, never as a generic accent-font rule. -->
            <glyph font="C00ST" from="&#x00AD;" to="-"/>
            <!-- PERSJ p. 134 uses C19ST on the opening parenthesis only. -->
            <glyph font="C19ST" from="(" to="("/>
            <glyph font="C00SM" from="º" to="[sic]"/>
            <glyph font="C00SM" from="2" to="½"/>
            <glyph font="C00Sdod" from="#" to="≠"/>
            <glyph font="C00Sdod" from="$" to="&#x0483;"/>
            <glyph font="C00gla" from="&amp;" to="÷"/>
            <glyph font="C42C" from="µ" to="&#x030D;"/>
            <glyph font="C64C" from="µ" to="&#x030D;"/>
            <glyph font="C24G" from="¾" to="&#x1FFD;"/>
            <!-- Cyrillic and Latin, pp. 1–2. C00R shares C00C's numeral sign
                 and single guillemets, but has its own double guillemets. -->
            <glyph font="C00C" from="&amp;" to="№"/>
            <glyph font="C00C" from="'" to="‘"/>
            <glyph font="C00C" from="µ" to="&#x030D;"/>
            <glyph font="C00R" from="&amp;" to="№"/>
            <glyph font="C00R" from="'" to="’"/>
            <glyph font="C00R" from="µ" to="&#x030D;"/>
            <glyph font="C00R" from="œ" to="«"/>
            <glyph font="C00R" from="Œ" to="»"/>
            <glyph font="C00L" from="µ" to="&#x030D;"/>
            <glyph font="C00L" from="Ë" to="ˈ"/>
            <glyph font="C00L" from="ë" to="ˌ"/>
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

            <!-- Retain the attested decomposed Greek capitals. -->
            <glyph font="C12G" from="I" to="Ι&#x0308;&#x0301;"/>
            <glyph font="C22G" from="U" to="Υ&#x0306;"/>
        </rules>
    </xsl:variable>

    <!-- Expand grouped declarations once. Fonts with only explicit glyphs
         cannot fall through to a general alphabet table. -->
    <xsl:variable name="font-definitions" as="element(definitions)">
        <definitions>
            <xsl:for-each select="$rules/*[@codes]">
                <xsl:variable name="definition" select="."/>
                <xsl:for-each select="tokenize(@codes, ' ')">
                    <font name="{.}" type="{local-name($definition)}">
                        <xsl:copy-of select="$definition/(@marks | @spacing | @table | @keys)"/>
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
                <xsl:variable name="width" select="if (self::aliases) then 8
                    else if (self::range and @start castable as xs:integer and @end castable as xs:integer)
                    then xs:integer(@end) - xs:integer(@start) + 1 else 0"/>
                <xsl:variable name="columns" select="('source', 'latin', 'cyrillic', 'old-cyrillic', 'greek')"/>
                <xsl:if test="not(deep-equal(for $column in * return local-name($column), $columns))">
                    <xsl:sequence select="concat('Incorrect columns in range ', $label, '.')"/>
                </xsl:if>
                <xsl:if test="$width le 0 or string-length(source) ne $width">
                    <xsl:sequence select="concat('Incorrect width in range ', $label, '.')"/>
                </xsl:if>
                <xsl:for-each select="* except source">
                    <xsl:variable name="tokens" select="tokenize(., '\s+')"/>
                    <xsl:variable name="keys" select="../source"/>
                    <xsl:if test="count($tokens) ne $width">
                        <xsl:sequence select="concat('Incorrect width in range ', $label, '.')"/>
                    </xsl:if>
                    <xsl:for-each select="$tokens">
                        <xsl:if test="not(. = ($special, '(sic)', '---') or matches(., '^(\P{M}?\p{M}+|\P{M})$'))
                                      or contains(., '&#xFFFD;')
                                      or (contains(., '?') ne (substring($keys, position(), 1) = '?'))">
                            <xsl:sequence select="concat('Invalid cell in range ', $label, ': ', .)"/>
                        </xsl:if>
                    </xsl:for-each>
                </xsl:for-each>
                <xsl:if test="self::range and (number(@start) le number(preceding-sibling::range[1]/@end)
                              or number(@start) lt 33 or number(@end) gt 255)">
                    <xsl:sequence select="concat('Invalid slot numbers in range ', $label, '.')"/>
                </xsl:if>
            </xsl:for-each>
            <xsl:if test="count(distinct-values(string-to-codepoints($source-table))) ne string-length($source-table)">
                <xsl:sequence select="'Duplicate source character.'"/>
            </xsl:if>
            <xsl:if test="(count($cyrillic-table), count($latin-table), count($old-cyrillic-table),
                           count($greek-table)) != string-length($source-table)">
                <xsl:sequence select="'Unaligned character table.'"/>
            </xsl:if>
            <xsl:if test="$rules/*[not(self::base or self::accent or self::alphabet or self::greek or self::glyph or self::symbols)]
                          or $rules/symbols[not(@table=('C','G','ST')) or not(normalize-space(@keys))]
                          or $rules/*[not(self::glyph) and not(normalize-space(@codes))]
                          or $font-definitions/font[not(matches(@name, '^C[0-9]{2}([CLRG]|ST)$'))
                              and not(@type='symbols' and @name=('C00SM','C00Sdod','C00gla','C00heb'))]
                          or $font-definitions/font[@type='greek' and not(ends-with(@name,'G'))]
                          or $font-definitions/font[@type=('alphabet','accent') and not(matches(@name,'(C|L|ST)$'))]
                          or count(distinct-values($font-definitions/font/@name)) ne count($font-definitions/font)">
                <xsl:sequence select="'Invalid or duplicate font definition.'"/>
            </xsl:if>
            <xsl:if test="$rules/*[self::accent or self::alphabet or self::greek][not(@marks)]
                          or $rules/*[@marks and not(matches(@marks, '^\p{M}+$'))]">
                <xsl:sequence select="'Invalid combining marks.'"/>
            </xsl:if>
            <xsl:if test="$rules/*[@spacing and (not(@marks) or not(matches(@spacing,'^[^\s?&#xFFFD;]\p{M}*$')))]">
                <xsl:sequence select="'Invalid spacing sign.'"/>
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
    <xsl:variable name="defaults" select="$styles//w:styles/w:docDefaults/w:rPrDefault/w:rPr"/>
    <xsl:variable name="default-character"
        select="($styles//w:styles/w:style[@w:type='character' and @w:default=('1','true','on')])[1]"/>
    <xsl:variable name="default-paragraph"
        select="($styles//w:styles/w:style[@w:type='paragraph' and @w:default=('1','true','on')])[1]"/>
    <xsl:variable name="slots" select="('ascii','hAnsi','eastAsia','cs')"/>

    <xsl:function name="trans:chain" as="element(w:rPr)*">
        <xsl:param name="type" as="xs:string"/>
        <xsl:param name="id" as="xs:string?"/>
        <xsl:param name="seen" as="xs:string*"/>
        <xsl:if test="$id and not($id = $seen)">
            <xsl:variable name="style" select="key('style', concat($type, ':', $id), $styles)[1]"/>
            <xsl:sequence select="$style/w:rPr,
                trans:chain($type, $style/w:basedOn/@w:val, ($seen, $id))"/>
        </xsl:if>
    </xsl:function>

    <!-- A style toggles bold/italic when enabled; direct formatting sets an
         absolute value. Count a basedOn ancestor only once, even for cycles. -->
    <xsl:function name="trans:toggle" as="xs:boolean">
        <xsl:param name="run" as="element(w:r)"/>
        <xsl:param name="inherited" as="element(w:rPr)*"/>
        <xsl:param name="property" as="xs:string"/>
        <xsl:variable name="direct" select="$run/w:rPr/w:*[local-name()=$property]"/>
        <xsl:sequence select="if ($direct) then not($direct/@w:val=('0','false','off'))
            else count($inherited/w:*[local-name()=$property][not(@w:val=('0','false','off'))]) mod 2 = 1"/>
    </xsl:function>

    <xsl:function name="trans:inherited" as="element(w:rPr)*">
        <xsl:param name="run" as="element(w:r)"/>
        <xsl:variable name="paragraph" select="$run/ancestor::w:p[1]"/>
        <xsl:variable name="character-style" select="$run/w:rPr/w:rStyle/@w:val"/>
        <xsl:variable name="paragraph-style" select="$paragraph/w:pPr/w:pStyle/@w:val"/>
        <xsl:sequence select="(
            trans:chain('character', if (key('style', concat('character:', $character-style), $styles))
                then $character-style else $default-character/@w:styleId, ()),
            trans:chain('paragraph', if (key('style', concat('paragraph:', $paragraph-style), $styles))
                then $paragraph-style else $default-paragraph/@w:styleId, ()),
            $defaults)"/>
    </xsl:function>

    <xsl:function name="trans:fonts" as="element(f)*">
        <xsl:param name="run" as="element(w:r)"/>
        <xsl:param name="inherited" as="element(w:rPr)*"/>
        <!-- A path across the sequence would reorder the layers into document order. -->
        <xsl:variable name="cascade" select="for $props in ($run/w:rPr, $inherited) return $props/w:rFonts"/>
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
                        <xsl:variable name="bold" select="trans:toggle($run, $inherited, if ($slot='cs') then 'bCs' else 'b')"/>
                        <xsl:variable name="italic" select="trans:toggle($run, $inherited, if ($slot='cs') then 'iCs' else 'i')"/>
                        <xsl:attribute name="face" select="if ($italic and $bold) then 'bold-italic'
                            else if ($italic) then 'italic' else if ($bold) then 'bold' else 'regular'"/>
                    </xsl:if>
                    <xsl:if test="$font-definitions/font[@name = $font-name]">
                        <xsl:attribute name="target" select="if (ends-with($font-name,'ST')
                            or $font-definitions/font[@name=$font-name]/@table='ST')
                            then $old-cyrillic-font else $main-font"/>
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
    <xsl:function name="trans:cell" as="xs:string?">
        <xsl:param name="script" as="xs:string"/>
        <xsl:param name="char" as="xs:string"/>
        <xsl:if test="contains($source-table, $char)">
            <xsl:variable name="index" select="string-length(substring-before($source-table, $char)) + 1"/>
            <xsl:sequence select="if ($script = 'L') then $latin-table[$index]
                else if ($script = 'G') then $greek-table[$index]
                else if ($script = 'ST') then $old-cyrillic-table[$index]
                else $cyrillic-table[$index]"/>
        </xsl:if>
    </xsl:function>

    <!-- The three Greek faces use different pairs of slots. There is no
         supplied bold italic face: do not guess which face Word synthesizes. -->
    <xsl:function name="trans:greek-quote" as="xs:string?">
        <xsl:param name="font" as="xs:string"/>
        <xsl:param name="face" as="xs:string"/>
        <xsl:param name="char" as="xs:string"/>
        <xsl:variable name="pair" select="if ($face='regular') then '»¼'
            else if ($face='bold') then 'º»' else if ($face='italic') then '¼½' else ''"/>
        <xsl:sequence select="if ($font='C00G' and $face='regular' and $char='½') then '͵'
            else if ($char = substring($pair, 1, 1)) then '«'
            else if ($char = substring($pair, 2, 1)) then '»' else ()"/>
    </xsl:function>

    <xsl:function name="trans:decode" as="xs:string?">
        <xsl:param name="font" as="element(font)"/>
        <xsl:param name="char" as="xs:string"/>
        <xsl:param name="face" as="xs:string"/>
        <xsl:param name="cell" as="xs:string?"/>
        <xsl:variable name="base" select="$cell[not(. = $special)]"/>
        <xsl:variable name="font-code" select="$font/@name"/>
        <xsl:variable name="script" select="($font/@table, substring($font-code, 4))[1]"/>
        <xsl:variable name="marks" select="string($font/@marks)"/>
        <xsl:variable name="below" select="replace($marks, '[^&#x0323;-&#x0328;&#x032C;-&#x0330;]', '')"/>
        <xsl:variable name="override" select="$rules/glyph[@font = $font-code and @from = $char]"/>
        <xsl:choose>
            <xsl:when test="$override">
                <xsl:sequence select="string($override/@to)"/>
            </xsl:when>
            <xsl:when test="matches($char, '[\s\p{Z}\p{M}]')">
                <xsl:sequence select="$char"/>
            </xsl:when>
            <xsl:when test="$font/@type='symbols' and not(contains($font/@keys, $char))"/>
            <!-- Punctuation surrounding an accented glyph is not accented. -->
            <xsl:when test="$font/@type != 'base' and $font/@type != 'symbols'
                            and matches($char, '[.,:;!?()*–—/''&quot;‘’“”\-]')">
                <xsl:sequence select="$char"/>
            </xsl:when>
            <xsl:when test="$font/@type = 'individual'"/>
            <xsl:when test="$script='G' and contains('º»¼½', $char)">
                <xsl:sequence select="trans:greek-quote($font-code, $face, $char)"/>
            </xsl:when>
            <xsl:when test="$script='G' and $char='¿'">
                <xsl:sequence select="if ($face='bold') then '×' else '˚'[$face!='bold-italic']"/>
            </xsl:when>
            <!-- Keep spacing signs separate from the marks on letters. -->
            <xsl:when test="$marks and $script=('C','L','G') and $char='¾'">
                <xsl:sequence select="$font/@spacing/string()"/>
            </xsl:when>
            <xsl:when test="$script=('C','L') and $char='˙'
                            and substring($font-code,2,2)=('05','19','20','26','28','31')">
                <xsl:sequence select="$font/@spacing/string()"/>
            </xsl:when>
            <xsl:when test="$script='G' and contains('ˇ˘˙˚˛', $char)">
                <xsl:sequence select="translate($char, 'ˇ˘˙˚˛', '&#x1FEF;&#x1FCF;&#x1FDE;&#x1FDD;¨')"/>
            </xsl:when>
            <xsl:when test="($script='ST' and contains('ˇ˘˙˚˛', $char))
                            or ($script=('C','L','R') and ($char='ˇ' or ($char='˛' and $face='regular')
                                or (not($marks) and $face='regular' and $char=('˘','˙'))))">
                <xsl:sequence select="$char"/>
            </xsl:when>
            <xsl:when test="$script=('C','L') and $face='regular' and $char='˙'
                and not(substring($font-code,2,2)=('05','19','20','26','28','31','41'))">
                <xsl:sequence select="'˙'"/>
            </xsl:when>
            <xsl:when test="$script=('C','L') and $face='regular' and $char='˘'
                and ($font-code=('C04L','C65L','C77C','C78C') or
                    substring($font-code,2,2)=('01','02','03','06','08','09'))">
                <xsl:sequence select="'˘'"/>
            </xsl:when>
            <xsl:when test="$font/@type = 'greek'">
                <xsl:variable name="lower" select="$font-code=('C21G','C23G')"/>
                <!-- Only the attested faces carry these marks. Preserve spacing
                     accents verbatim; NFC must never touch adjacent characters. -->
                <xsl:choose>
                    <xsl:when test="not($base) or contains('ÝýõöгвЊбпЉ', $char)
                        or ($char='©' and not($font-code=('C01G','C02G')))
                        or ($char='{' and $font-code='C21G' and $face='italic')"/>
                    <xsl:when test="matches($char, '[A-Za-zŸáâãäçè©]')
                        or ($char=('š','›') and ($face='bold' or $lower))
                        or ($char=('Ü','é','Õ') and $lower)
                        or ($char='Õ' and $face='regular' and number(substring($font-code,2,2)) le 17)">
                        <xsl:sequence select="normalize-unicode(concat($base, $marks), 'NFC')"/>
                    </xsl:when>
                    <xsl:otherwise><xsl:sequence select="$base"/></xsl:otherwise>
                </xsl:choose>
            </xsl:when>
            <!-- Both r slots retain their own lower mark in every accent family. -->
            <xsl:when test="$script=('L','C','R') and $char=('º','»')">
                <xsl:sequence select="concat($base, translate($marks, $below, ''))"/>
            </xsl:when>
            <!-- Italic O/o with cedilla, not D/d. The attached cedilla is
                 retained even in the ogonek fonts; neither mark is doubled. -->
            <xsl:when test="$script='L' and $char=('À','à') and ends-with($face,'italic')">
                <xsl:sequence select="concat(if ($char='À') then 'O' else 'o', '&#x0327;',
                    translate($marks, '&#x0327;&#x0328;', ''))"/>
            </xsl:when>
            <!-- The Russian italic glyph here is not the V in the other faces. -->
            <xsl:when test="$font-code='C00R' and $face='italic' and $char='ç'"/>
            <!-- No mapping may emit a status token or an empty base plus marks. -->
            <xsl:when test="not($base)"/>
            <xsl:when test="not($marks)"><xsl:sequence select="$base"/></xsl:when>
            <!-- ST letters, including three-legged te and phi, carry the accent.
                 The brackets, titla, tilde, diaeresis and (sic) do not. -->
            <xsl:when test="$script='ST'">
                <xsl:sequence select="if ($char='ƒ') then 'ƒ'
                    else if (($char='¬' or matches($base, '^\p{L}$'))
                             and not(contains('1ıˆ˜', $char)))
                    then concat($base, $marks) else $base"/>
            </xsl:when>
            <xsl:when test="$char=('¸','¹')">
                <xsl:sequence select="if ($char='¸' and $script='C' and $face='regular')
                    then concat($base,$below) else $base"/>
            </xsl:when>
            <xsl:when test="$script='L' and $char=('Ë','ë')">
                <xsl:sequence select="if ($char='Ë') then 'ˈ' else 'ˌ'"/>
            </xsl:when>
            <xsl:when test="$script='L' and (contains('ÑñÔôÜü', $char)
                             or (ends-with($face,'italic') and contains('ìøùú', $char)))">
                <xsl:sequence select="concat($base, translate($marks,'&#x0327;&#x0328;',''))"/>
            </xsl:when>
            <xsl:when test="$script='C' and $char='&amp;'">
                <xsl:sequence select="concat('№', $marks)"/>
            </xsl:when>
            <!-- Fixed signs and symbols whose marks differ from the family.
                 The ordinary punctuation rule above still protects prose. -->
            <xsl:when test="contains('#¥«¼½ÞıŒœŠ‚„…‰™ˆ', $char)
                or ($script='C' and $char='_' and $face='regular')
                or ($font-code='C01C' and $face='regular' and contains('†‡¯ƒ˜', $char))
                or ($font-code='C01C' and $face!='bold-italic' and contains('¦°', $char))
                or ($font-code='C01L' and $face='regular' and contains('¦ƒ', $char))">
                <xsl:sequence select="$base"/>
            </xsl:when>
            <xsl:when test="$char='µ'">
                <xsl:sequence select="concat('&#x030D;', $marks[$script='L' and $face='regular'])"/>
            </xsl:when>
            <xsl:when test="($script='C' and $face='bold' and $char='ƒ')
                            or ($script='C' and $face='regular' and $char='‹')">
                <xsl:sequence select="concat($base, translate($marks, $below, ''))"/>
            </xsl:when>
            <xsl:when test="$char=('¬','&#x00AD;')">
                <!-- The negative sign and soft hyphen acquired marks in series 21.
                     In a few later series only the upper component survives. -->
                <xsl:variable name="plain" select="number(substring($font-code,2,2)) le 20
                    or $font-code=('C65L','C72L','C73C','C77C','C78C')
                    or ($char='¬' and (($font-code='C28C' and $face='regular')
                        or ($font-code='C41C' and $face=('bold','italic'))))"/>
                <xsl:sequence select="if ($plain) then $base
                    else if ($font-code=('C57L','C67L','C68L','C70L','C79C'))
                    then concat($base, translate($marks, $below, ''))
                    else concat($base, $marks)"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:sequence select="concat($base, $marks)"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>

    <!-- 10. Plan conversions in document order and report unresolved runs.
         The trace and the Word output use the same per-character results. -->
    <xsl:template name="inspect">
        <xsl:param name="fonts" as="element(f)*"/>
        <xsl:param name="complex-script" as="xs:boolean"/>
        <xsl:variable name="characters" as="element(c)*">
            <xsl:for-each select="string-to-codepoints(.)">
                <xsl:variable name="slot" select="trans:slot(., $complex-script)"/>
                <xsl:variable name="char" select="codepoints-to-string(.)"/>
                <xsl:variable name="font" select="($fonts[@slot=$slot],
                    $fonts[$slot=('ascii','hAnsi') and @slot=('ascii','hAnsi')])[1]"/>
                <xsl:variable name="rule" select="$font-definitions/font[@name=$font/@name]"/>
                <xsl:variable name="script" select="($rule/@table, substring($font/@name,4))[1]"/>
                <xsl:variable name="cell" select="if ($rule and $rule/@type!='individual'
                    and (not($rule/@keys) or contains($rule/@keys, $char)))
                    then trans:cell($script, $char) else ()"/>
                <xsl:variable name="value" select="if (not($font/@legacy)) then $char
                    else if ($rule) then trans:decode($rule, $char, $font/@face, $cell) else ()"/>
                <!-- Report the slot independently of whether its entire run survives.
                     A spacing sign can exist in accents but not in the base font. -->
                <xsl:variable name="context" select="$cell='context-dependent'
                    or ($script='L' and $char=('À','à')) or ($font/@name='C00R' and $char='ç')
                    or ($rule/@marks and $char='¾' and $script=('C','L','G'))
                    or ($rule/@marks and $script='G' and contains('š›Õ', $char))
                    or ($rule/@marks and $script=('C','L') and contains('¸µ¬&#x00AD;', $char))"/>
                <c slot="{$font/@slot}" in="{$char}" out="{$value}"
                    mapping="{if (not($font/@legacy)) then 'ordinary'
                        else if ($rule and $context) then 'context-dependent'
                        else if ($value) then 'mapped'
                        else if ($cell='unassigned') then 'unassigned' else 'unidentified'}"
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
            <xsl:for-each-group select="$characters" group-adjacent="concat(@slot,':',@rule,':',@mapping)">
                <span slot="{@slot}" rule="{@rule}" mapping="{@mapping}" in="{string-join(current-group()/@in, '')}"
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
                    <xsl:variable name="inherited" select="trans:inherited(.)"/>
                    <xsl:variable name="fonts" select="trans:fonts(., $inherited)"/>
                    <!-- cs and rtl are on/off properties, not toggles. -->
                    <xsl:variable name="properties" select="(w:rPr, $inherited)"/>
                    <xsl:variable name="complex-script" select="exists((
                        $properties[w:cs][1]/w:cs, $properties[w:rtl][1]/w:rtl
                        )[not(@w:val=('0','false','off'))])"/>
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
                                    <xsl:with-param name="complex-script" select="$complex-script"/>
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
        <xsl:if test="not(normalize-space($old-cyrillic-font)) or matches($old-cyrillic-font, '^C[0-9]')">
            <xsl:message terminate="yes">Expected a non-legacy Old Cyrillic output font.</xsl:message>
        </xsl:if>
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
