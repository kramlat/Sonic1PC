#!/usr/bin/perl
use strict; use warnings;
# Ocean Wind: takes the user's edited foreground sheet (user.pam), re-shades its loops, adds the mirrored third loop and the connector chunks
# (derived from make_foreground_sheet.pl)
# Ocean Wind foreground chunk sheet: 16 columns x 6 rows of 128x128 chunks (room for 256 chunks: 16 x 16). Genesis-quantised colours, transparent background.
my ($COLS,$ROWS)=(16,6); my ($W,$H)=($COLS*128,$ROWS*128);
my @px=((0)x($W*$H)); load_user();
sub rgb{ 0x1000000|($_[0]<<16)|($_[1]<<8)|$_[2] }
my %c=(
 outline=>rgb(109,73,36), sandL=>rgb(255,255,182), sandM=>rgb(255,219,146), sandS=>rgb(219,182,109), sandK=>rgb(182,146,73),
 woodL=>rgb(255,182,73), woodM=>rgb(219,146,36), woodD=>rgb(146,73,0), woodO=>rgb(73,36,0), frost=>rgb(255,255,255), rail=>rgb(255,219,109),
 leaf=>rgb(0,182,36), leafD=>rgb(0,109,36), trunk=>rgb(219,146,73), trunkD=>rgb(146,73,36),
 rockL=>rgb(255,219,182),rockM=>rgb(219,182,146),rockD=>rgb(146,109,73),rockO=>rgb(73,36,36),grass=>rgb(73,182,0),grassD=>rgb(0,109,0),
 red=>rgb(255,73,73),redD=>rgb(182,36,36),redH=>rgb(255,146,146),
 woodH=>rgb(255,219,109), woodS=>rgb(182,109,36), blue=>rgb(36,109,255),blueD=>rgb(0,73,182),blueH=>rgb(109,182,255), cream=>rgb(255,255,219), creamD=>rgb(219,219,182), shade=>rgb(219,182,109), shade2=>rgb(182,146,73),
);
# a piece is drawn in a window: origin (OX,OY), size (PW,PH); drawing outside it is clipped
my ($OX,$OY,$PW,$PH)=(0,0,128,128);
sub win{ ($OX,$OY,$PW,$PH)=($_[0]*128,$_[1]*128,($_[2]//1)*128,($_[3]//1)*128); }
sub put{ my($x,$y,$col)=@_; $x=int($x); $y=int($y); return if $x<0||$y<0||$x>=$PW||$y>=$PH; $px[($OY+$y)*$W+$OX+$x]=$col; }
sub rect{ my($x0,$y0,$x1,$y1,$col)=@_; for my $y($y0..$y1){ for my $x($x0..$x1){ put($x,$y,$col);} } }
sub sandpx{ my($x,$y,$d)=@_; return $c{outline} if $d<2; return $c{sandL} if $d<6; my $col=$c{sandM}; $col=$c{sandS} if (($x*7+$y*13)%11)==0; $col=$c{sandK} if (($x*5+$y*3)%29)==0; $col }
sub sand{ my($h,$x0,$x1)=@_; $x0//=0; $x1//=$PW-1; for my $x($x0..$x1){ my $t=int($h->($x)); $t=0 if $t<0; for my $y($t..$PH-1){ put($x,$y,sandpx($x,$y,$y-$t)); } } }
sub flat{ my $v=shift; sub{ $v } }
my ($L,$Hh)=(96,32);
sub solid{ for my $y(0..$PH-1){for my $x(0..$PW-1){ my $col=$c{sandM}; $col=$c{sandS} if (($x*7+$y*13)%11)==0; $col=$c{sandK} if (($x*5+$y*3)%29)==0; put($x,$y,$col);}} }
# ---- wood parts ----

# one shaded wood column/row tone by position f in 0..1 across the thickness (light on top/left, dark below/right), with a little grain
sub woodtone{ my($f,$x,$y)=@_; my $col= $f<0.10?$c{woodH}: $f<0.30?$c{woodL}: $f<0.58?$c{woodM}: $f<0.80?$c{woodS}: $c{woodD}; $col=$c{woodS} if $col==$c{woodM} && (($x*3+$y*7)%19)==0; $col=$c{woodL} if $col==$c{woodS} && 0; $col }
sub castshadow{ my($x0,$x1,$y,$rows)=@_; $rows//=4; for my $r(0..$rows-1){ for my $x($x0..$x1){ put($x,$y+$r,(($x+$r)%2)?$c{shade2}:$c{shade}) if (($x+$r)%2==0 || $r<$rows-1); } } }
sub plank_deck{ my($x0,$x1,$y)=@_; rect($x0,$y,$x1,$y+1,$c{frost}); rect($x0,$y+1,$x1,$y+1,$c{woodH});
 for my $x($x0..$x1){ my $pl=int(($x+0)/16); for my $d(2..13){ my $f=($d-2)/11; my $col=woodtone($f,$x,$y+$d); $col=$c{woodL} if ($pl%2)==1 && $col==$c{woodM}; put($x,$y+$d,$col); } }
 for(my $x=$x0+(16-$x0%16)%16;$x<=$x1;$x+=16){ rect($x,$y+2,$x,$y+13,$c{woodO}); rect($x+1,$y+2,$x+1,$y+13,$c{woodH}); }
 for(my $x=$x0+6;$x<=$x1;$x+=16){ put($x,$y+8,$c{woodD}); put($x+1,$y+8,$c{woodD}); }
 rect($x0,$y+14,$x1,$y+14,$c{woodD}); rect($x0,$y+15,$x1,$y+15,$c{woodO}); rect($x0,$y+16,$x1,$y+17,$c{woodS}) if 0; }
sub rail{ my($x0,$x1,$ytop,$ybot)=@_; rect($x0,$ytop+2,$x1,$ytop+2,$c{woodH}); rect($x0,$ytop+3,$x1,$ytop+3,$c{rail}); rect($x0,$ytop+4,$x1,$ytop+4,$c{woodS}); rect($x0,$ytop+5,$x1,$ytop+5,$c{woodD});
 rect($x0,$ybot-7,$x1,$ybot-7,$c{woodH}); rect($x0,$ybot-6,$x1,$ybot-6,$c{rail}); rect($x0,$ybot-5,$x1,$ybot-5,$c{woodS}); rect($x0,$ybot-4,$x1,$ybot-4,$c{woodD});
 for(my $x=$x0;$x<=$x1;$x+=32){ for my $xx($x..$x+3){ for my $y($ytop..$ybot-1){ put($xx,$y,woodtone(($xx-$x)/3.5,$xx,$y)); } } rect($x,$ytop,$x+3,$ytop,$c{woodO}); rect($x+4,$ytop+1,$x+4,$ybot-1,$c{woodO}) if 0; } }
sub post{ my($x,$y0,$y1)=@_; for my $xx($x..$x+11){ my $f=($xx-$x)/11.5; for my $y($y0..$y1){ put($xx,$y,woodtone($f*0.95+0.04,$xx,$y)); } put($xx,$y0,$c{woodH}); }
 rect($x,$y0,$x,$y1,$c{woodO}) if 0; rect($x+11,$y0,$x+11,$y1,$c{woodO});
 for(my $y=$y0+8;$y<=$y1;$y+=24){ rect($x,$y,$x+11,$y,$c{woodD}); rect($x,$y+1,$x+11,$y+2,$c{woodS}); rect($x+1,$y+1,$x+4,$y+1,$c{woodH}); } }
# a sloped plank run: top(x) gives the deck's top y; draws deck, rail and (optionally) rail posts every 32
sub sloped_deck{ my($f,$x0,$x1,$rails)=@_; for my $x($x0..$x1){ my $t=int($f->($x)); put($x,$t,$c{frost}); put($x,$t+1,$c{woodH}); for my $d(2..13){ put($x,$t+$d,woodtone(($d-2)/11,$x,$t+$d)); } put($x,$t+14,$c{woodD}); put($x,$t+15,$c{woodO});
   if(($x%16)==0){ for my $d(2..13){ put($x,$t+$d,$c{woodO}); } }
   if($rails){ put($x,$t-18,$c{woodH}); put($x,$t-17,$c{rail}); put($x,$t-16,$c{woodS}); put($x,$t-15,$c{woodD}); } }
 if($rails){ for(my $x=$x0;$x<=$x1;$x+=32){ my $t=int($f->($x+1)); for my $xx($x..$x+3){ for my $y($t-22..$t-1){ put($xx,$y,woodtone(($xx-$x)/3.5,$xx,$y)); } } rect($x,$t-22,$x+3,$t-22,$c{woodO}); } } }
sub rock{ my($x,$y)=@_; my $col=$c{rockM}; $col=$c{rockL} if (($x+int($y/12)*5)%17)<3; $col=$c{rockD} if (($y%24)==0)||(($x*3+$y)%41)==0; put($x,$y,$col); }

sub load_user{ open my $f,'<:raw','user.pam' or die; my $hdr=''; while(<$f>){ $hdr.=$_; last if /^ENDHDR/; } local $/; my $d=<$f>; close $f; my $n=length($d)/4; for my $i(0..$n-1){ my($r,$g,$b,$a)=unpack('CCCC',substr($d,$i*4,4)); $px[$i]=$a>=128?(0x1000000|($r<<16)|($g<<8)|$b):0; } }
sub A{ my($x,$y)=@_; return 0 if $x<0||$y<0||$x>=$W||$y>=$H; $px[$y*$W+$x]?1:0 }
sub PI(){3.14159265358979}
# ---- re-shade the loops (rows 4-5, 256 x 256 blocks at columns 0-1 and 2-3) ----
my @mask; for my $i(0..$#px){ $mask[$i]=$px[$i]?1:0 }
sub M{ my($x,$y)=@_; return 0 if $x<0||$y<0||$x>=$W||$y>=$H; $mask[$y*$W+$x] }
my ($RI,$RO,$CY)=(104,120,120);
sub shade_block{ my($bx,$fe,$mir)=@_; my $ox=$bx*128; my $oy=4*128;
  my ($cx,$cy)=($ox+128,$oy+$CY);
  my @new;
  for my $ly(0..255){ for my $lx(0..255){ my $x=$ox+$lx; my $y=$oy+$ly; next unless M($x,$y);
    my $dx=$x-$cx; my $dy=$y-$cy; my $d=sqrt($dx*$dx+$dy*$dy);
    my $edge=!(M($x-1,$y)&&M($x+1,$y)&&M($x,$y-1)&&M($x,$y+1));
    my $col;
    if($ly>=224 && $ly<=239 && ($mir?($lx>=255-$fe):($lx<=$fe))){ $col=undef; } elsif($d>=$RI-1.2 && $d<=$RO+1.2){ # the ring
      my $f=($d-$RI)/($RO-$RI); $f=0 if $f<0; $f=1 if $f>1;
      my ($nx,$ny)=($dx/($d||1),$dy/($d||1)); my $lit=-($nx+$ny)/sqrt(2); # light from the upper left
      my $s=$lit>=0?1:-1; my $k=abs($lit)*2.2; $k=1 if $k>1; my $ff=0.5+($f-0.5)*(-$s)*$k; # facing the light: the outer edge is bright
      $ff=0.5+($f-0.5)*($lit>=0?-$k:$k);
      $col=woodtone($ff,$x,$y);
      my $ang=atan2($dy,$dx); my $seg=($ang+PI)/(2*PI)*40; my $fr=$seg-int($seg);
      $col=$c{woodD} if $fr<0.06 && $f>0.12 && $f<0.9;
      $col=$c{woodH} if $fr>0.06 && $fr<0.12 && $f>0.12 && $f<0.9 && $lit>0;
      if($fr>0.48&&$fr<0.56 && $f>0.4 && $f<0.6){ $col=$c{woodO}; }
      $col=$c{frost} if $d>=$RI-0.2 && $d<$RI+1.1;
    } elsif($ly>=96+128-128 && $ly>=224-0 && $ly<=239){ # (the floor, y 224..239 of the block)
      $col=undef;
    } else { $col=undef }
    $new[$ly*256+$lx]=$col; $new[$ly*256+$lx]=$c{woodO} if $edge && defined $col && !($d>=$RI-0.2&&$d<$RI+1.1);
  } }
  # write back the ring pixels
  for my $ly(0..255){ for my $lx(0..255){ my $v=$new[$ly*256+$lx]; $px[($oy+$ly)*$W+$ox+$lx]=$v if defined $v; } }
}
shade_block(0,255); shade_block(2,144);
# floor (y 224..239) and posts/legs below it or beside the ring: redo as decks and posts in columns
sub reshade_rest{ my($bx,$fe,$ext,$mir)=@_; my $ox=$bx*128; my $oy=4*128; my ($cx,$cy)=($ox+128,$oy+$CY);
  # the floor: every column that has pixels in the band y 224..239 and is outside the ring's annulus there
  for my $lx($mir?(255-$ext):0 .. ($mir?255:$ext)){ my $x=$ox+$lx; my $y0=$oy+224; next unless M($x,$y0+8) || ($lx>144 && $lx<=$fe && $bx==2);
    for my $d(0..15){ my $y=$y0+$d; next unless M($x,$y) || ($lx>144 && $bx==2); my $dx=$x-$cx; my $dy=$y-$cy; my $r=sqrt($dx*$dx+$dy*$dy); next if $r>=$RI-1.2 && $r<=$RO+1.2 && $d>1 && $x>$ox+0 && ($dy>0) && abs($dx)<60 && 0;
      my $col; if($d<2){ $col=$d==0?$c{frost}:$c{woodH} } elsif($d<14){ $col=woodtone(($d-2)/11,$x,$y); $col=$c{woodL} if (int($lx/16)%2)==1 && $col==$c{woodM}; $col=$c{woodO} if ($lx%16)==0; $col=$c{woodH} if ($lx%16)==1 && $d<13; $col=$c{woodD} if ($lx%16)==6 && $d==8; } elsif($d==14){ $col=$c{woodD} } else { $col=$c{woodO} }
      my $inring=($r>=$RI-1.2 && $r<=$RO+1.2);
      $px[$y*$W+$x]=$col unless $inring && ($mir?($lx<255-$fe):($lx>$fe)); } }
  if($bx==2 && $fe>144){ for my $d(0..15){ $px[($oy+224+$d)*$W+$ox+$fe]=$c{woodO}; } for my $yy(240..255){ for my $xx(168..179){ my $f=($xx-168)/11.5; my $col=woodtone($f*0.95+0.04,$ox+$xx,$oy+$yy); $col=$c{woodO} if $xx==179; $col=$c{woodD} if (($yy-240)%12)==0 && $yy>240; $px[($oy+$yy)*$W+$ox+$xx]=$col; } } for my $d(0..15){ $mask[($oy+224+$d)*$W+$ox+$fe]=1; } }
  # posts below the floor (y >= 240): contiguous column runs
  my $y=$oy+244; my $lx=0; while($lx<256){ if(M($ox+$lx,$y)){ my $s=$lx; $lx++ while $lx<256&&M($ox+$lx,$y); my $e=$lx-1; my $w=$e-$s+1;
      for my $yy($oy+240..$oy+255){ for my $xx($s..$e){ next unless M($ox+$xx,$yy); my $f=($xx-$s)/($w-0.01); my $col=woodtone($f*0.95+0.04,$ox+$xx,$yy); $col=$c{woodO} if $xx==$e; $col=$c{woodD} if (($yy-$oy-240)%12)==0 && $yy>$oy+240; $col=$c{woodH} if $xx==$s+1 && 0; $px[$yy*$W+$ox+$xx]=$col; } } } else { $lx++ } }
  # the vertical leg (loops 2 and 3): rebuilt as one clean 16 px column from the ring's side (y 121) down to the floor (y 223): bright outer edge, darker inside, the white running edge on the inside like the ring, a seam every 24 px
  if($bx==4){ for my $ly(121..223){ for my $lx(215..255){ $px[($oy+$ly)*$W+$ox+$lx]=0; } }
    for my $ly(121..223){ for my $lx(232..247){ my $col=woodtone(($lx-232)/16.0+0.02,$ox+$lx,$oy+$ly);
        $col=$c{woodO} if $lx==247; $col=$c{frost} if $lx==232;
        my $r=($ly-121)%24; if($r==0){ $col=$c{woodD} if $lx>232&&$lx<247 } elsif($r==1){ $col=$c{woodH} if $lx>232&&$lx<240 } elsif($r==2){ $col=$c{woodS} if $lx>240&&$lx<247 }
        $px[($oy+$ly)*$W+$ox+$lx]=$col; } } }
  if($bx==2){ for my $ly(121..223){ for my $lx(0..40){ $px[($oy+$ly)*$W+$ox+$lx]=0; } }
    for my $ly(121..223){ for my $lx(8..23){ my $col=woodtone(($lx-8)/16.0+0.02,$ox+$lx,$oy+$ly);
        $col=$c{woodO} if $lx==8; $col=$c{frost} if $lx==23; 
        my $r=($ly-121)%24; if($r==0){ $col=$c{woodD} if $lx>8&&$lx<23 } elsif($r==1){ $col=$c{woodH} if $lx>8&&$lx<14 } elsif($r==2){ $col=$c{woodS} if $lx>14&&$lx<23 }
        $px[($oy+$ly)*$W+$ox+$lx]=$col; } } }
  # braces (thin diagonals under the ring): woodM with a dark side
}
reshade_rest(0,255,255); reshade_rest(2,144,144);
# the cross braces of loop 1 are thin lines: keep their pixels but make them woodS/woodD
for my $y(4*128..6*128-1){ for my $x(0..255){ my $v=$px[$y*$W+$x]; if($v && ($v==$c{woodM}||$v==$c{outline}) && !(M($x-1,$y)&&M($x+1,$y)&&M($x,$y-1)&&M($x,$y+1))){ } } }
# ---- the third loop: the second one mirrored (block at columns 4-5) ----
for my $y(0..255){ for my $x(0..255){ $px[(4*128+$y)*$W+4*128+$x]=$px[(4*128+$y)*$W+2*128+(255-$x)]; } }
for my $y(4*128..6*128-1){ for my $x(4*128..6*128-1){ $mask[$y*$W+$x]=$px[$y*$W+$x]?1:0; } }
shade_block(4,144,1); reshade_rest(4,144,144,1);
# ---- connectors (row 3, chunks 52 to 60): they join the loops' floor (deck top at y 96 of the lower chunk) to piers ----
# 52 low pier middle (rails, deck at y 96, open below)
win(4,3); rail(0,127,76,96); plank_deck(0,127,96); post(10,112,127); post(106,112,127);
# 53 rails start (deck full width, rail begins at x 16 with an end post), 54 mirrored
win(5,3); plank_deck(0,127,96); rail(16,127,76,96); post(10,112,127); post(106,112,127);
win(6,3); plank_deck(0,127,96); rail(0,111,76,96); post(10,112,127); post(106,112,127);
# 55/56 pier ramp: deck from the loop floor's y 96 up to the pier's y 48 (and down)
win(7,3); { my $f=sub{ 96-48*$_[0]/127 }; sloped_deck($f,0,127,1); post(14,int($f->(19))+16,127); post(102,int($f->(107))+16,127); }
win(8,3); { my $f=sub{ 48+48*$_[0]/127 }; sloped_deck($f,0,127,1); post(22,int($f->(27))+16,127); post(106,int($f->(111))+16,127); }
# 57 plain floor on posts (the loops' own floor), 58/59 sand meets the floor
win(9,3); plank_deck(0,127,96); post(10,112,127); post(106,112,127);
win(10,3); sand(sub{ 96 },0,63); plank_deck(64,127,96); post(76,112,127); post(110,112,127); castshadow(0,63,96,0);
win(11,3); sand(sub{ 96 },64,127); plank_deck(0,63,96); post(10,112,127); post(42,112,127);
# 60 posts only (to carry a deck down the chunks below it)
win(12,3); post(10,0,127); post(106,0,127);
# ---- write ----
open my $o,'>:raw','out.pam' or die;
print $o "P7\nWIDTH $W\nHEIGHT $H\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n";
for my $p(@px){ print $o $p?pack('CCCC',($p>>16)&255,($p>>8)&255,$p&255,255):pack('CCCC',0,0,0,0); }
close $o;
