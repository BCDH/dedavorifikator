<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    xmlns:trans="http://transpoetika.org/ns" exclude-result-prefixes="xs trans w" version="2.0">
    
    <!--VERSION: 1.1.0-->

    <!-- Use an absolute URI for secondary output when no principal output URI is set. -->
    <xsl:param name="report-uri" as="xs:string" select="''"/>
    <xsl:param name="styles-uri" as="xs:string" select="''"/>
    <xsl:param name="strict" as="xs:boolean" select="false()"/>
    <xsl:param name="source-sha256" as="xs:string" select="''"/>
    <xsl:param name="converter-revision" as="xs:string" select="''"/>
    <xsl:param name="part-name" as="xs:string" select="'word/document.xml'"/>
    <xsl:output method="xml" indent="no"/>
    
    <!--font mapping for Cyrillic, Latin and Greek-->
    <xsl:variable name="mainFont">Cambria</xsl:variable>
    <!--font mapping for Old Cyrillic-->
    <xsl:variable name="OCSFont">Bukyvede</xsl:variable>

    <!--source encoding table-->
    <xsl:variable name="s33-47"><![CDATA[!"#$%&'()*+,-./]]></xsl:variable>
    <xsl:variable name="s48-63"><![CDATA[0123456789:;<=>?]]></xsl:variable>
    <xsl:variable name="s64-79">@ABCDEFGHIJKLMNO</xsl:variable>
    <xsl:variable name="s80-95">PQRSTUVWXYZ[\]^_</xsl:variable>
    <xsl:variable name="s96-111">`abcdefghijklmno</xsl:variable>
    <xsl:variable name="s112-126">pqrstuvwxyz{|}~</xsl:variable>
    <xsl:variable name="s130-140">‚ƒ„…†‡ˆ‰Š‹Œ</xsl:variable>
    <xsl:variable name="s145-156">‘’“”•–—˜™š›œ</xsl:variable>
    <xsl:variable name="s159">Ÿ</xsl:variable>
    <xsl:variable name="s161-167">¡¢£¤¥¦§</xsl:variable>
    <xsl:variable name="s169-179">©ª«¬­®¯°±²³</xsl:variable>
    <xsl:variable name="s180-189">´µ¶·¸¹º»¼½</xsl:variable>
    <xsl:variable name="s190-207">¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏ</xsl:variable>
    <xsl:variable name="s209-220">ÑÒÓÔÕÖ×ØÙÚÛÜ</xsl:variable>
    <xsl:variable name="s221-239">ÝÞßàáâãäåæçèéêëìíîï</xsl:variable>
    <xsl:variable name="s241-253">ñòóôõö÷øùúûüý</xsl:variable>
    <xsl:variable name="s255">ÿ</xsl:variable>

    <!--extras-->
    <xsl:variable name="sextra">гвЊбпЉ</xsl:variable>
    <xsl:variable name="lextra">ъь“łѣ]</xsl:variable>
    <xsl:variable name="cextra">ъь“ыѣ]</xsl:variable>

    <!--C00L Table-->
    <xsl:variable name="l33-47"><![CDATA[!“✝◀%◆'()*+,-./]]></xsl:variable>
    <xsl:variable name="l48-63"><![CDATA[0123456789:;<=>?]]></xsl:variable>
    <xsl:variable name="l64-79">ŽABCDEFGHIJKLMNO</xsl:variable>
    <xsl:variable name="l80-95">PQRSTUVWXYZŠĐĆČ_</xsl:variable>
    <xsl:variable name="l96-111">žabcdefghijklmno</xsl:variable>
    <xsl:variable name="l112-126">pqrstuvwxyzšđćč</xsl:variable>
    <xsl:variable name="l130-140">‚ƒ„…†§ˆ[]~“</xsl:variable>
    <xsl:variable name="l145-156">‘’“”•–—˜™£×„</xsl:variable>
    <xsl:variable name="l159">ß</xsl:variable>
    <xsl:variable name="l161-167">←→↑↓{¦C</xsl:variable>
    <xsl:variable name="l169-179">¿†}¬-D⎺|‿‿ǯ</xsl:variable>
    <xsl:variable name="l180-189"><![CDATA[Ʒ'X·<>ṛṛ«»]]></xsl:variable>
    <xsl:variable name="l190-207">¾˚DŁЬЪØÆŒI?ɱ?'ðŐϑ\</xsl:variable>
    <xsl:variable name="l209-220">ȚŰ＞Șʌʒ×ɔʃʔƟÇ</xsl:variable>
    <xsl:variable name="l221-239">Ý€LdłьъøæœVŋſə‚?őż‿</xsl:variable>
    <xsl:variable name="l241-253">țű＜ș?g÷ļņŗĭçý</xsl:variable>
    <xsl:variable name="l255">ÿ</xsl:variable>


    <!--C00C Table-->
    <xsl:variable name="c33-47"><![CDATA[!“✝◀%◆'()*+,-./]]></xsl:variable>
    <xsl:variable name="c48-63"><![CDATA[0123456789:;<=>?]]></xsl:variable>
    <xsl:variable name="c64-79">ЖАБЦДЕФГХИЈКЛМНО</xsl:variable>
    <xsl:variable name="c80-95">ПЉРСТУВЊЏЏЗШЂЋЧ_</xsl:variable>
    <xsl:variable name="c96-111">жабцдефгхијклмно</xsl:variable>
    <xsl:variable name="c112-126">пљрстувњџџзшђћч</xsl:variable>
    <xsl:variable name="c130-140">‚ƒ„…†§ˆ[]~“</xsl:variable>
    <xsl:variable name="c145-156">‘’“”•–—˜™іı„</xsl:variable>
    <xsl:variable name="c159">?</xsl:variable>
    <xsl:variable name="c161-167">←→Ґґ{¦C</xsl:variable>
    <xsl:variable name="c169-179">Ѿѿ}¬-D⎺|‿‿ǯ</xsl:variable>
    <xsl:variable name="c180-189"><![CDATA[Ʒ'X·<>??«»]]></xsl:variable>
    <xsl:variable name="c190-207">.˚ЯЫЬЪЮЭЩІЙѪѦꙖѨѤѬѢ</xsl:variable>
    <xsl:variable name="c209-220">ѠЇЄꙊѲЅ×тѰЩѺѴ</xsl:variable>
    <xsl:variable name="c221-239">Ё€Lяыьъюэщ?йѫѧꙗѩѥѭѣ</xsl:variable>
    <xsl:variable name="c241-253">ѡїєꙋѳѕ÷пѱщѻѵё</xsl:variable>
    <xsl:variable name="c255">?</xsl:variable>

    <!--C00ST Table-->
    <xsl:variable name="st33-47"><![CDATA[!“≠×%№?()*+,-./]]></xsl:variable>
    <xsl:variable name="st48-63"><![CDATA[·?????єѥӡꙁ:;<=>?]]></xsl:variable>
    <xsl:variable name="st64-79">ЖАБЦДЕФГХИЇКЛМНО</xsl:variable>
    <xsl:variable name="st80-95">ПЉРСТУВЊЏЪꙀШЂЋЧ_</xsl:variable>
    <xsl:variable name="st96-111">жабцдефгхиїклмно</xsl:variable>
    <xsl:variable name="st112-126">пљрстувњџъꙁшђћч</xsl:variable>
    <xsl:variable name="st130-140">‚ꙿ„…†§ˆ[]~“</xsl:variable>
    <xsl:variable name="st145-156">‘’“”•–—˜™іı„</xsl:variable>
    <xsl:variable name="st159">Ѯ</xsl:variable>
    <xsl:variable name="st161-167">Чч???¦C</xsl:variable>
    <xsl:variable name="st169-179">Ѿѿ????⎺|???</xsl:variable>
    <xsl:variable name="st180-189"><![CDATA[???НҤҥ?҂?ъ]]></xsl:variable>
    <xsl:variable name="st190-207">ы?ЯЫЬЪЮЭЩІЙѪѦꙖѨѤѬѢ</xsl:variable>
    <xsl:variable name="st209-220">ѠЇЄꙊѲЅ×тѰЩѺѴ</xsl:variable>
    <xsl:variable name="st221-239">ꙑы?яыьъюэщ?йѫѧꙗѩѥѭѣ</xsl:variable>
    <xsl:variable name="st241-253">ѡ?єꙋѻѕ?ꙃѱщ?ѵ?</xsl:variable>
    <xsl:variable name="st255">?</xsl:variable>

    <!--C00G Table-->
    <xsl:variable name="g33-47"><![CDATA[!"✝◀%?'()*+,-./]]></xsl:variable>
    <xsl:variable name="g48-63"><![CDATA[0123456789:;<=>?]]></xsl:variable>
    <xsl:variable name="g64-79">?ΑΒΧΔΕΦΓΗΙῳΚΛΜΝΟ</xsl:variable>
    <xsl:variable name="g80-95">ΠΘΡΣΤΥῃΩΞΨΖ[?]??</xsl:variable>
    <xsl:variable name="g96-111">?αβχδεφγηιςκλμνο</xsl:variable>
    <xsl:variable name="g112-126">πθρστυᾳωξψζ{|}?</xsl:variable>

    <!-- A literal question mark is valid only at the question mark slot.
         Elsewhere a question mark reserves an unverified glyph. -->
    <xsl:variable name="s-table" as="xs:string"
        select="concat($sextra,$s33-47,$s48-63,$s64-79,$s80-95,$s96-111,$s112-126,$s130-140,$s145-156,$s159,$s161-167,$s169-179,$s180-189,$s190-207,$s209-220,$s221-239,$s241-253,$s255)"/>
    <xsl:variable name="c-table" as="xs:string"
        select="concat($cextra,$c33-47,$c48-63,$c64-79,$c80-95,$c96-111,$c112-126,$c130-140,$c145-156,$c159,$c161-167,$c169-179,$c180-189,$c190-207,$c209-220,$c221-239,$c241-253,$c255)"/>
    <xsl:variable name="l-table" as="xs:string"
        select="concat($lextra,$l33-47,$l48-63,$l64-79,$l80-95,$l96-111,$l112-126,$l130-140,$l145-156,$l159,$l161-167,$l169-179,$l180-189,$l190-207,$l209-220,$l221-239,$l241-253,$l255)"/>
    <xsl:variable name="st-table" as="xs:string"
        select="concat($cextra,$st33-47,$st48-63,$st64-79,$st80-95,$st96-111,$st112-126,$st130-140,$st145-156,$st159,$st161-167,$st169-179,$st180-189,$st190-207,$st209-220,$st221-239,$st241-253,$st255)"/>
    <xsl:variable name="g-table" as="xs:string"
        select="concat($cextra,$g33-47,$g48-63,$g64-79,$g80-95,$g96-111,$g112-126)"/>
    <xsl:variable name="g-keys" select="concat($sextra,$s33-47,$s48-63,$s64-79,$s80-95,$s96-111,$s112-126)"/>

    <!-- C00 fontovi.pdf pp. 5–6. PERSJ-only evidence is intentionally
         restricted to the individual glyphs attested in the print audit. -->
    <xsl:variable name="rules" as="element(rules)">
        <rules>
            <base codes="C00L C00C C00R C00ST C00G"/>
            <accent codes="C01ST" marks="̃"/>
            <accent codes="C02ST" marks="̓"/>
            <accent codes="C03ST" marks="̏"/>
            <accent codes="C04ST" marks="̑"/>
            <accent codes="C05ST" marks="̔"/>
            <accent codes="C06ST" marks="̀"/>
            <accent codes="C07ST" marks="́"/>
            <accent codes="C08ST" marks="̓́"/>
            <accent codes="C09ST" marks="҃"/>
            <accent codes="C01C C01L" marks="̀"/>
            <accent codes="C02C C02L" marks="́"/>
            <accent codes="C03C C03L" marks="̏"/>
            <accent codes="C04C C04L" marks="̑"/>
            <accent codes="C05C C05L" marks="̄"/>
            <accent codes="C06C C06L" marks="̌"/>
            <accent codes="C07C C07L" marks="̍"/>
            <accent codes="C08C C08L" marks="̂"/>
            <accent codes="C09C C09L" marks="̆"/>
            <accent codes="C10C C10L" marks="̇"/>
            <accent codes="C11C C11L" marks="̣"/>
            <accent codes="C12C C12L" marks="̈"/>
            <accent codes="C13C C13L" marks="̯"/>
            <accent codes="C14C C14L" marks="̃"/>
            <accent codes="C15C C15L" marks="̥"/>
            <accent codes="C16C C16L" marks="̧"/>
            <accent codes="C17C C17L" marks="̨"/>
            <accent codes="C18C C18L" marks="̊"/>
            <accent codes="C19C C19L" marks="̄́"/>
            <accent codes="C20C C20L" marks="̄̀"/>
            <accent codes="C21C C21L" marks="̮"/>
            <accent codes="C22C C22L" marks="̣́"/>
            <accent codes="C23C C23L" marks="̥́"/>
            <accent codes="C24C C24L" marks="̨́"/>
            <accent codes="C25C C25L" marks="̬"/>
            <accent codes="C26C C26L" marks="̈́"/>
            <accent codes="C28C C28L" marks="̄̆"/>
            <accent codes="C29C C29L" marks="̧́"/>
            <accent codes="C30C C30L" marks="̣̍"/>
            <accent codes="C31C C31L" marks="̄̄"/>
            <accent codes="C32C C32L" marks="̋"/>
            <accent codes="C33C C33L" marks="̓́"/>
            <accent codes="C34C C34L" marks="̇̃"/>

            <!-- Special legacy slots. There is no general C5xC script conversion. -->
            <!-- PERSJ p. 134 uses C19ST on the opening parenthesis only. -->
            <glyph font="C19ST" from="(" to="("/>
            <!-- PERSJ p. 143: historical decimal i (U+0456), distinct from C00ST i (и). -->
            <glyph font="C00ST" from="ı" to="і"/>
            <glyph font="C00ST" from="´" to="&#x0483;"/>
            <glyph font="C00ST" from="ç" to="&#x0308;"/>
            <!-- C00ST slots 191 and 253 are width variants of fita (PERSJ pp. 482 and 74). -->
            <glyph font="C00ST" from="¿" to="ѳ"/>
            <glyph font="C00ST" from="ý" to="ѳ"/>
            <glyph font="C00ST" from="ÿ" to="ѯ"/>
            <glyph font="C00C" from="ı" to="ı"/>
            <glyph font="C00L" from="ı" to="ı"/>
            <glyph font="C00L" from="#" to="#"/>
            <glyph font="C00L" from="&amp;" to="&amp;"/>
            <glyph font="C00R" from="œ" to="«"/>
            <glyph font="C00R" from="Œ" to="»"/>
            <!-- Latin slot 186 has a ring below. Slot 187 retains the dot below. -->
            <glyph font="C00L" from="º" to="r&#x0325;"/>
            <glyph font="C02L" from="º" to="r&#x0325;&#x0301;"/>
            <!-- PERSJ vol. I attests these C00L slots in italic. The mapping applies to all styles. -->
            <glyph font="C00L" from="ę" to="ę̃"/>
            <glyph font="C00L" from="į" to="į̃"/>
            <glyph font="C00L" from="&#xE001;" to="ę̀"/>
            <glyph font="C00L" from="&#xE003;" to="ą̃"/>
            <glyph font="C00L" from="&#xE004;" to="ę̂"/>
            <glyph font="C00L" from="&#xE005;" to="ė̃"/>
            <glyph font="C00L" from="&#xE006;" to="ǯ́"/>
            <glyph font="C00L" from="&#xE007;" to="ö̀"/>
            <glyph font="C00L" from="&#xE008;" to="ų̃"/>
            <!-- Cedilla below, distinct from the ogonek in ę̃. -->
            <glyph font="C00L" from="&#xE009;" to="ȩ̃"/>
            <glyph font="C02C" from="›" to="і́"/>
            <!-- C00 fontovi.pdf p. 3, slots 131, 132 and 137, outside the Greek ASCII rows. -->
            <glyph font="C00G" from="ƒ" to="ƒ"/>
            <glyph font="C00G" from="„" to="„"/>
            <glyph font="C00G" from="‰" to="["/>
            <glyph font="C00G" from="â" to="ϝ"/>
            <glyph font="C00G" from="¶" to="·"/>
            <glyph font="C01G" from="J" to="ᾠ"/>
            <glyph font="C17G" from="r" to="ρ̑"/>
            <glyph font="C37C" from="e" to="ệ"/>
            <glyph font="C37C" from="o" to="ộ"/>
            <glyph font="C37L" from="e" to="ệ"/>
            <glyph font="C37L" from="o" to="ộ"/>
            <glyph font="C38L" from="e" to="ẹ̑"/>
            <glyph font="C38L" from="o" to="ọ̑"/>
            <glyph font="C51C" from="e" to="ẹ̄"/>
            <glyph font="C53C" from="e" to="ẹ̃"/>
            <glyph font="C55C" from="e" to="ę̑"/>
            <glyph font="C55C" from="i" to="ų̑"/>
            <glyph font="C56C" from="e" to="ę̄"/>
            <glyph font="C65L" from="e" to="ė́"/>
            <glyph font="C66L" from="u" to="ū̃"/>
            <glyph font="C70L" from="o" to="ǫ̋"/>

            <!-- Columns follow $greek-keys, including O before U in both cases. -->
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
            <greek codes="C16G" letters="α?ηι?υω?????????" marks="̃"/>
            <greek codes="C17G" letters="α?ηι?υω?????????" marks="̑"/>
            <greek codes="C18G" letters="ᾱ??ῑ?ῡ??Ᾱ??Ῑ?Ῡ??" marks="́"/>
            <greek codes="C19G" letters="ᾱ??ῑ?ῡ??Ᾱ??Ῑ?Ῡ??" marks="̀"/>
            <greek codes="C20G" letters="ᾱ??ῑ?ῡ??Ᾱ??Ῑ?Ῡ??"/>
            <greek codes="C22G" letters="?????ῠ??????????"/>
        </rules>
    </xsl:variable>
    <xsl:variable name="greek-keys" select="'aehiouwrAEHIOUWR'"/>

    <xsl:variable name="definitions" as="element(definitions)">
        <definitions>
            <xsl:for-each select="$rules/*[@codes]">
                <xsl:variable name="def" select="."/>
                <xsl:for-each select="tokenize(@codes, ' ')">
                    <font name="{.}" type="{local-name($def)}">
                        <xsl:copy-of select="$def/(@marks | @letters)"/>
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

    <!-- No translate() with a possibly missing or short target. Empty sequence
         always means "retain this entire run for review". -->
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
        <xsl:variable name="code" select="$font/@name"/>
        <xsl:variable name="special" select="$rules/glyph[@font = $code and @from = $char]"/>
        <xsl:choose>
            <xsl:when test="$special">
                <xsl:sequence select="string($special/@to)"/>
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
                <xsl:variable name="vowel" select="trans:lookup($greek-keys, $font/@letters, $char)"/>
                <xsl:sequence select="if ($vowel) then concat($vowel, $font/@marks) else ()"/>
            </xsl:when>
            <xsl:when test="$code = 'C00G'">
                <xsl:sequence select="if (matches($char, '[‘’“”–—]')) then $char
                    else trans:lookup($g-keys, $g-table, $char)"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:variable name="table" select="if (ends-with($code, 'L')) then $l-table
                    else if (ends-with($code, 'ST')) then $st-table else $c-table"/>
                <xsl:variable name="base" select="trans:lookup($s-table, $table, $char)"/>
                <xsl:sequence select="if (not($base)) then ()
                    else if ($font/@marks and matches($base, '\p{L}')) then concat($base, $font/@marks)
                    else $base"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>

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
            <xsl:variable name="s" select="key('style', concat($type, ':', $id), $styles)[1]"/>
            <xsl:sequence select="$s/w:rPr/w:rFonts,
                trans:chain($type, $s/w:basedOn/@w:val, ($seen, $id))"/>
        </xsl:if>
    </xsl:function>

    <xsl:function name="trans:fonts" as="element(f)*">
        <xsl:param name="run" as="element(w:r)"/>
        <xsl:variable name="p" select="$run/ancestor::w:p[1]"/>
        <xsl:variable name="cascade" select="(
            $run/w:rPr/w:rFonts,
            trans:chain('character', $run/w:rPr/w:rStyle/@w:val, ()),
            trans:chain('character', $default-character/@w:styleId, ()),
            trans:chain('paragraph', $p/w:pPr/w:pStyle/@w:val, ()),
            trans:chain('paragraph', $default-paragraph/@w:styleId, ()),
            $defaults)"/>
        <xsl:for-each select="$slots">
            <xsl:variable name="slot" select="."/>
            <xsl:variable name="theme" select="if (.='cs') then 'cstheme' else concat(.,'Theme')"/>
            <xsl:variable name="layer" select="$cascade[@w:*[local-name()=($slot,$theme)]][1]"/>
            <xsl:variable name="attr" select="($layer/@w:*[local-name()=$theme],
                                               $layer/@w:*[local-name()=$slot])[1]"/>
            <xsl:if test="$attr">
                <xsl:variable name="name" select="string($attr)"/>
                <xsl:variable name="style" select="$layer/ancestor::w:style[1]"/>
                <f slot="{$slot}" name="{$name}" origin="{if ($style) then
                    concat($style/@w:type, ':', $style/@w:styleId)
                    else if ($layer/ancestor::w:docDefaults) then 'defaults' else 'direct'}">
                    <xsl:if test="matches($name, '^C[0-9]')">
                        <xsl:attribute name="legacy">yes</xsl:attribute>
                    </xsl:if>
                    <xsl:if test="$definitions/font[@name = $name]">
                        <xsl:attribute name="target" select="if (ends-with($name,'ST')) then $OCSFont else $mainFont"/>
                    </xsl:if>
                </f>
            </xsl:if>
        </xsl:for-each>
    </xsl:function>

    <xsl:function name="trans:slot" as="xs:string">
        <xsl:param name="cp" as="xs:integer"/>
        <xsl:param name="complex" as="xs:boolean"/>
        <xsl:sequence select="if ($complex) then 'cs'
            else if ($cp lt 128) then 'ascii'
            else if (($cp ge 1424 and $cp le 2303) or ($cp ge 64336 and $cp le 65279)) then 'cs'
            else if (($cp ge 11904 and $cp le 40959) or ($cp ge 44032 and $cp le 55203)
                  or ($cp ge 65280 and $cp le 65519)) then 'eastAsia'
            else 'hAnsi'"/>
    </xsl:function>

    <xsl:template name="inspect">
        <xsl:param name="fonts" as="element(f)*"/>
        <xsl:variable name="complex" select="exists(../w:rPr/*[self::w:cs or self::w:rtl]
            [not(@w:val=('0','false','off'))])"/>
        <xsl:variable name="chars" as="element(c)*">
            <xsl:for-each select="string-to-codepoints(.)">
                <xsl:variable name="slot" select="trans:slot(., $complex)"/>
                <xsl:variable name="char" select="codepoints-to-string(.)"/>
                <xsl:variable name="f" select="($fonts[@slot=$slot],
                    $fonts[$slot=('ascii','hAnsi') and @slot=('ascii','hAnsi')])[1]"/>
                <xsl:variable name="rule" select="$definitions/font[@name=$f/@name]"/>
                <xsl:variable name="value" select="if (not($f/@legacy)) then $char
                    else if ($rule) then trans:decode($rule, $char) else ()"/>
                <c slot="{$f/@slot}" in="{$char}" out="{$value}"
                    rule="{if (not($f/@legacy)) then 'ordinary'
                      else if (not($rule)) then 'unknown-font'
                      else if (not($value)) then 'unknown-glyph'
                      else if ($rules/glyph[@font=$f/@name and @from=$char]) then 'glyph'
                      else $rule/@type}"/>
            </xsl:for-each>
        </xsl:variable>
        <t element="{local-name()}">
            <xsl:if test="not(ancestor-or-self::*[@xml:space][1]/@xml:space='preserve')
                and $fonts[@slot='ascii']/@name=('C00C','C00R') and matches(., '\n\s+')">
                <xsl:attribute name="normalize">yes</xsl:attribute>
            </xsl:if>
            <xsl:for-each-group select="$chars" group-adjacent="concat(@slot,':',@rule)">
                <span slot="{@slot}" rule="{@rule}" in="{string-join(current-group()/@in, '')}"
                    out="{string-join(current-group()/@out, '')}"/>
            </xsl:for-each-group>
        </t>
    </xsl:template>

    <xsl:function name="trans:text" as="xs:string">
        <xsl:param name="t" as="element(t)"/>
        <xsl:variable name="s" select="string-join($t/span/@out, '')"/>
        <xsl:sequence select="if ($t/@normalize) then replace($s, '\n\s+', ' ') else $s"/>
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

    <!-- Reject malformed tables before reporting or emitting any converted text. -->
    <xsl:function name="trans:range-errors" as="xs:string?">
        <xsl:param name="label" as="xs:string"/>
        <xsl:param name="width" as="xs:integer"/>
        <xsl:param name="columns" as="xs:string*"/>
        <xsl:if test="some $column in $columns satisfies string-length($column) ne $width">
            <xsl:sequence select="concat('Incorrect width in range ', $label, '.')"/>
        </xsl:if>
    </xsl:function>

    <xsl:template name="validate-mappings">
        <xsl:variable name="errors" as="xs:string*">
            <xsl:sequence select="trans:range-errors('extra', 6, ($sextra, $lextra, $cextra))"/>
            <xsl:sequence select="trans:range-errors('33-47', 15,
                ($s33-47, $l33-47, $c33-47, $st33-47, $g33-47))"/>
            <xsl:sequence select="trans:range-errors('48-63', 16,
                ($s48-63, $l48-63, $c48-63, $st48-63, $g48-63))"/>
            <xsl:sequence select="trans:range-errors('64-79', 16,
                ($s64-79, $l64-79, $c64-79, $st64-79, $g64-79))"/>
            <xsl:sequence select="trans:range-errors('80-95', 16,
                ($s80-95, $l80-95, $c80-95, $st80-95, $g80-95))"/>
            <xsl:sequence select="trans:range-errors('96-111', 16,
                ($s96-111, $l96-111, $c96-111, $st96-111, $g96-111))"/>
            <xsl:sequence select="trans:range-errors('112-126', 15,
                ($s112-126, $l112-126, $c112-126, $st112-126, $g112-126))"/>
            <xsl:sequence select="trans:range-errors('130-140', 11,
                ($s130-140, $l130-140, $c130-140, $st130-140))"/>
            <xsl:sequence select="trans:range-errors('145-156', 12,
                ($s145-156, $l145-156, $c145-156, $st145-156))"/>
            <xsl:sequence select="trans:range-errors('159', 1,
                ($s159, $l159, $c159, $st159))"/>
            <xsl:sequence select="trans:range-errors('161-167', 7,
                ($s161-167, $l161-167, $c161-167, $st161-167))"/>
            <xsl:sequence select="trans:range-errors('169-179', 11,
                ($s169-179, $l169-179, $c169-179, $st169-179))"/>
            <xsl:sequence select="trans:range-errors('180-189', 10,
                ($s180-189, $l180-189, $c180-189, $st180-189))"/>
            <xsl:sequence select="trans:range-errors('190-207', 18,
                ($s190-207, $l190-207, $c190-207, $st190-207))"/>
            <xsl:sequence select="trans:range-errors('209-220', 12,
                ($s209-220, $l209-220, $c209-220, $st209-220))"/>
            <xsl:sequence select="trans:range-errors('221-239', 19,
                ($s221-239, $l221-239, $c221-239, $st221-239))"/>
            <xsl:sequence select="trans:range-errors('241-253', 13,
                ($s241-253, $l241-253, $c241-253, $st241-253))"/>
            <xsl:sequence select="trans:range-errors('255', 1,
                ($s255, $l255, $c255, $st255))"/>
            <xsl:for-each select="($s-table, $g-keys, $greek-keys)">
                <xsl:if test="count(distinct-values(string-to-codepoints(.))) ne string-length(.)">
                    <xsl:sequence select="'Duplicate source character.'"/>
                </xsl:if>
            </xsl:for-each>
            <xsl:if test="(some $table in ($c-table, $l-table, $st-table)
                            satisfies string-length($table) ne string-length($s-table))
                          or string-length($g-keys) ne string-length($g-table)
                          or $rules/greek[not(@letters) or string-length(@letters) ne string-length($greek-keys)]">
                <xsl:sequence select="'Unaligned character table.'"/>
            </xsl:if>
            <xsl:if test="$rules/*[not(self::base or self::accent or self::greek or self::glyph)]
                          or $rules/*[not(self::glyph) and not(normalize-space(@codes))]
                          or $definitions/font[not(matches(@name, '^C[0-9]{2}([CLRG]|ST)$'))]
                          or count(distinct-values($definitions/font/@name)) ne count($definitions/font)">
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
                <xsl:if test="not(@font = $definitions/font/@name) or string-length(@from) ne 1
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

    <xsl:template match="w:r">
        <xsl:variable name="record" select="key('by-run', generate-id(), $plan)"/>
        <xsl:variable name="run" select="$record[@status='converted' and f/@target]"/>
        <xsl:variable name="fonts" as="element(w:rFonts)?">
            <xsl:if test="$run">
                <w:rFonts>
                    <xsl:copy-of select="w:rPr/w:rFonts/@* except w:rPr/w:rFonts/@w:*[local-name()=$run/f[@target]/@slot]"/>
                    <xsl:for-each select="$run/f[@target]">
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
                <xsl:with-param name="run" select="$run"/>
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
        <xsl:param name="run" as="element(run)?" select="()"/>
        <xsl:variable name="i" select="count(preceding-sibling::*[self::w:t or self::w:delText]) + 1"/>
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:choose>
                <xsl:when test="$run"><xsl:value-of select="trans:text($run/t[$i])"/></xsl:when>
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
