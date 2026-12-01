#!/usr/bin/perl
use strict; use warnings;
# Ocean Wind background chunk sheet: 16 x 4 chunks of 128x128, opaque. Genesis-quantised colours.
my ($COLS,$ROWS)=(16,4); my ($W,$H)=($COLS*128,$ROWS*128);
my @px=((0)x($W*$H));
sub rgb{ 0x1000000|($_[0]<<16)|($_[1]<<8)|$_[2] }
my %c=( sky1=>rgb(0,109,255), sky2=>rgb(0,146,255), sky3=>rgb(73,182,255), sky4=>rgb(146,219,255), sky5=>rgb(219,255,255),
 cloud=>rgb(255,255,255), cloudS=>rgb(219,255,255), cloudD=>rgb(146,219,255),
 sea1=>rgb(0,73,219), sea2=>rgb(0,109,255), sea3=>rgb(0,146,255), sea4=>rgb(73,182,255), spark=>rgb(219,255,255), foam=>rgb(255,255,255),
 isl1=>rgb(0,109,36), isl2=>rgb(0,146,36), isl3=>rgb(73,182,36), islSand=>rgb(255,219,146), haze=>rgb(73,146,219), hazeD=>rgb(36,109,182),
 rockL=>rgb(255,219,182),rockM=>rgb(219,182,146),rockD=>rgb(146,109,73),rockO=>rgb(73,36,36),grass=>rgb(73,182,0),grassD=>rgb(0,109,0), wood=>rgb(146,73,0), woodL=>rgb(219,146,36), woodD=>rgb(73,36,0), dark=>rgb(0,36,109),
);
my ($OX,$OY,$PW,$PH)=(0,0,128,128);
sub win{ ($OX,$OY,$PW,$PH)=($_[0]*128,$_[1]*128,($_[2]//1)*128,($_[3]//1)*128); }
sub put{ my($x,$y,$col)=@_; $x=int($x); $y=int($y); return if $x<0||$y<0||$x>=$PW||$y>=$PH; $px[($OY+$y)*$W+$OX+$x]=$col; }
sub rect{ my($x0,$y0,$x1,$y1,$col)=@_; for my $y($y0..$y1){ for my $x($x0..$x1){ put($x,$y,$col);} } }
sub fill{ my $col=shift; rect(0,0,$PW-1,$PH-1,$col); }
# vertical dither between two colours over y0..y1 (ordered 2x2 dither, 4 steps)
sub dither{ my($a,$b,$y0,$y1)=@_; my @m=([0,2],[3,1]); for my $y($y0..$y1){ my $t=($y-$y0)/($y1-$y0+1)*4; for my $x(0..$PW-1){ put($x,$y,($m[$y%2][$x%2]<$t)?$b:$a); } } }
sub cloud{ my($cx,$cy,$w,$h,$flat)=@_; # a puffy cloud made of discs, flat bottom, shaded underside
 my @discs; my $n=int($w/18)+2; for my $i(0..$n-1){ my $x=$cx-$w/2+($i+0.5)*$w/$n; my $r=$h*(0.55+0.45*sin(3.14159265*($i+0.5)/$n)); push @discs,[$x,$cy-$r*0.35,$r]; }
 for my $y($cy-$h..$cy){ for my $x($cx-$w/2-10..$cx+$w/2+10){ my $in=0; for my $d(@discs){ my $dx=$x-$d->[0]; my $dy=$y-$d->[1]; if($dx*$dx+$dy*$dy<=$d->[2]*$d->[2]){ $in=1; last } } next unless $in; my $dep=($y-($cy-$h))/$h; put($x,$y,$dep>0.8?$c{cloudD}:($dep>0.6?$c{cloudS}:$c{cloud})); } } }
sub wavesea{ my($y0,$shift,$dens)=@_; # sea from y0 down: bands of blues with ripple highlights
 for my $y($y0..127){ my $d=($y-$y0)/(128-$y0); my $col=$d<0.15?$c{sea3}:($d<0.5?$c{sea2}:$c{sea1}); for my $x(0..127){ put($x,$y,$col); } }
 for(my $y=$y0+4;$y<128;$y+=7){ my $d=($y-$y0)/(128-$y0); my $len=6+int($d*14); for(my $x=(($y*13+$shift)%32);$x<128;$x+=32){ rect($x,$y,$x+$len,$y,$c{sea4}); rect($x+2,$y-1,$x+$len-2,$y-1,$c{spark}) if (($x+$y)%3)==0; } } }
# row 0: sky
win(0,0); fill($c{sky1});
win(1,0); dither($c{sky1},$c{sky2},0,127);
win(2,0); fill($c{sky2});
win(3,0); dither($c{sky2},$c{sky3},0,127);
win(4,0); fill($c{sky3});
win(5,0); dither($c{sky3},$c{sky4},0,127);
win(6,0); fill($c{sky4});
win(7,0); dither($c{sky4},$c{sky5},0,127);
# 8,9 sky with clouds on mid sky; 10,11 cloud on light sky (a 2-wide big cloud at 12,13); 14 small clouds; 15 wisps
win(8,0); fill($c{sky2}); cloud(64,70,70,26); cloud(20,110,40,14);
win(9,0); fill($c{sky3}); cloud(40,60,60,22); cloud(104,104,44,16);
win(10,0); fill($c{sky4}); cloud(64,90,84,30);
win(11,0); fill($c{sky3}); cloud(30,40,40,14); cloud(96,84,60,22);
win(12,0,2); fill($c{sky3}); cloud(128,100,200,60); cloud(48,50,50,16); cloud(214,40,50,16);
win(14,0); fill($c{sky2}); for my $k(0..5){ cloud(10+$k*24,30+($k*37)%80,24,8); }
win(15,0); fill($c{sky3}); for my $y(30,60,92){ for my $x(0..127){ put($x,$y+int(3*sin($x/10+$y)),$c{cloudS}); put($x,$y+1+int(3*sin($x/10+$y)),$c{cloud}); } }
# row 1: horizon (sky above y=60, sea below); island/cliff silhouettes
sub horizon{ fill($c{sky4}); dither($c{sky3},$c{sky4},0,59); rect(0,60,127,60,$c{haze}); wavesea(61,0,1); }
win(0,1); horizon();
win(1,1); horizon(); { for my $x(40..127){ my $dx=($x-110)/70; my $t=60-int(28*(1-$dx*$dx)); for my $y($t..60){ put($x,$y,$y<$t+3?$c{isl3}:($y<$t+9?$c{isl2}:$c{isl1})); } } for my $x(60..96){ put($x,60,$c{islSand}); } }
win(2,1); horizon(); { for my $x(0..127){ my $dx=($x-64)/70; my $t=60-int(34*(1-$dx*$dx)); next if $t>=60; for my $y($t..60){ put($x,$y,$y<$t+3?$c{isl3}:($y<$t+10?$c{isl2}:$c{isl1})); } } for my $px(30,52,88){ for my $y(18..34){ put($px,$y+int(10*abs(sin($px))),$c{wood}); } } for my $x(0..127){ put($x,60,$c{islSand}) if $x>10&&$x<118; } }
win(3,1); horizon(); { for my $x(0..90){ my $dx=($x-10)/80; my $t=60-int(22*(1-$dx*$dx)); next if $t>=60; for my $y($t..60){ put($x,$y,$y<$t+3?$c{isl3}:($y<$t+9?$c{isl2}:$c{isl1})); } } }
# 4,5 horizon with a far cliff and its arch (concept art)
win(4,1); horizon(); for my $x(0..127){ my $t=60-int(40*(($x<96)?1:(1-(($x-96)/32)**2*1))); next if $t>=60; for my $y($t..60){ put($x,$y,$y<$t+3?$c{grass}:rock_far($x,$y)); } }
sub rock_far{ my($x,$y)=@_; return $c{hazeD} if (($x*3+$y*5)%23)==0; return $c{haze} }
win(5,1); horizon(); for my $x(0..127){ my $t=60-int(40*(($x>32)?1:(1-((32-$x)/32)**2))); next if $t>=60; for my $y($t..60){ put($x,$y,$y<$t+3?$c{grass}:rock_far($x,$y)); } }
win(6,1); fill($c{sky4}); dither($c{sky3},$c{sky4},0,59); rect(0,60,127,60,$c{haze}); wavesea(61,16,1); # same horizon, shifted ripple (frame 2)
win(7,1); fill($c{sky4}); dither($c{sky3},$c{sky4},0,59); rect(0,60,127,60,$c{haze}); wavesea(61,8,1);
# row 2: sea only (4 wave frames), deep sea, shore foam
for my $k(0..3){ win($k,2); wavesea(0,$k*8,1); }
win(4,2); fill($c{sea1}); for(my $y=6;$y<128;$y+=12){ for(my $x=(($y*7)%24);$x<128;$x+=24){ rect($x,$y,$x+10,$y,$c{sea2}); } }
win(5,2); wavesea(0,4,1); for my $x(0..127){ my $y=100+int(4*sin($x/7)); put($x,$y,$c{foam}); put($x,$y+1,$c{spark}); put($x,$y+2,$c{foam}) if $x%3; for my $yy($y+3..127){ put($x,$yy,$c{islSand}) if $yy>$y+6; } }
# row 3: far cliffs with an arch (3 wide pieces drawn per chunk) and a distant timber trestle
sub cliff_chunk{ my($kind)=@_; fill($c{sky4}); dither($c{sky3},$c{sky4},0,50); for my $x(0..127){ for my $y(0..127){ my $in=($kind==0)?($x>20):($kind==1?1:($x<100)); next unless $in; my $top=($kind==0)?(8+int(($x<44?(44-$x)*0.9:0))):($kind==1?8:(8+int(($x>76?($x-76)*0.9:0)))); next if $y<$top; my $col=($y<$top+3)?$c{grass}:rock_far($x,$y); $col=$c{rockD} if (($x+$y*3)%37)==0; put($x,$y,$col); } }
 if($kind==1){ for my $x(32..96){ my $dx=($x-64)/32; my $t=int(70-30*sqrt(1-$dx*$dx)); for my $y($t..127){ put($x,$y,$c{sky3}); } for my $y(100..127){ put($x,$y,$c{sea2}) if $y>110; } } } }
win(0,3); cliff_chunk(0); win(1,3); cliff_chunk(1); win(2,3); cliff_chunk(2);
sub trestle{ fill($c{sky4}); dither($c{sky3},$c{sky4},0,59); rect(0,60,127,60,$c{haze}); wavesea(61,0,1); # silhouette deck at y=40, posts to the water, diagonal braces
 rect(0,36,127,40,$c{wood}); rect(0,36,127,36,$c{woodL}); for(my $x=8;$x<128;$x+=32){ rect($x,41,$x+4,70,$c{wood}); rect($x,41,$x,70,$c{woodL}); for my $i(0..24){ put($x+$i,41+$i,$c{wood}); put($x+32-$i,41+$i,$c{wood}) if $x+32-$i<128; } } rect(0,28,127,29,$c{woodL}); for(my $x=0;$x<128;$x+=16){ rect($x,28,$x+1,36,$c{wood}); } }
win(3,3); trestle(); win(4,3); trestle();
open my $o,'>:raw','bg.pam' or die;
print $o "P7\nWIDTH $W\nHEIGHT $H\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n";
for my $p(@px){ print $o $p?pack('CCCC',($p>>16)&255,($p>>8)&255,$p&255,255):pack('CCCC',0,0,0,0); }
close $o;
