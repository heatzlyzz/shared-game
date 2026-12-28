sub ed { my($f,@s)=@_; local $/; open F,"<:raw",$f or die $f; my $t=<F>; close F; while(@s){ my($a,$b)=splice(@s,0,2); my $i=index($t,$a); if($i<0){print "MISSING in $f: ".substr($a,0,70)."\n"; next} substr($t,$i,length $a)=$b } open F,">:raw",$f; print F $t; close F }
1;
