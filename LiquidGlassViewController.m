#import "LiquidGlassViewController.h"
#import "GlassPanelView.h"
#import "AppTileView.h"
#import "BlobView.h"

@interface LiquidGlassViewController () {
    CAGradientLayer *_gradientLayer;
    UIScrollView *_scrollView;
    UILabel *_clockLabel;
    UILabel *_dateLabel;
    NSTimer *_clockTimer;
    NSMutableArray<BlobView *> *_blobs;
    CGFloat _blobTime;
    GlassPanelView *_clockCard;
    GlassPanelView *_searchCard;
    GlassPanelView *_dockView;
    UIImageView *_searchIconView;
    UILabel *_searchTextView;
    BOOL _layoutDone;
    CADisplayLink *_displayLink;
}
@end

@implementation LiquidGlassViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    _blobs = [NSMutableArray array];
    _blobTime = 0.0f;
    _layoutDone = NO;

    // ── Background: soft, slowly shifting pastel gradient ──
    _gradientLayer = [CAGradientLayer layer];
    _gradientLayer.colors = @[
        (id)[UIColor colorWithRed:0.10 green:0.25 blue:0.60 alpha:0.20].CGColor,
        (id)[UIColor colorWithRed:0.80 green:0.20 blue:0.55 alpha:0.14].CGColor,
        (id)[UIColor colorWithRed:0.10 green:0.70 blue:0.70 alpha:0.12].CGColor,
        (id)[UIColor colorWithRed:0.95 green:0.80 blue:0.20 alpha:0.16].CGColor
    ];
    _gradientLayer.startPoint = CGPointMake(0.0, 0.0);
    _gradientLayer.endPoint = CGPointMake(1.0, 1.0);
    [self.view.layer insertSublayer:_gradientLayer atIndex:0];

    // ── Colorful blurred liquid blobs behind the glass ──
    [self addBlobWithColor:[UIColor colorWithRed:0.5 green:0.0 blue:0.5 alpha:1.0] alpha:0.28 radius:260 at:CGPointMake(0.55, -0.10)];
    [self addBlobWithColor:[UIColor colorWithRed:1.0 green:0.0 blue:1.0 alpha:1.0] alpha:0.24 radius:300 at:CGPointMake(0.85, 0.30)];
    [self addBlobWithColor:[UIColor colorWithRed:0.0 green:1.0 blue:1.0 alpha:1.0] alpha:0.26 radius:240 at:CGPointMake(0.20, 0.55)];
    [self addBlobWithColor:[UIColor colorWithRed:1.0 green:0.5 blue:0.0 alpha:1.0] alpha:0.22 radius:280 at:CGPointMake(0.75, 0.75)];
    [self addBlobWithColor:[UIColor colorWithRed:0.0 green:1.0 blue:0.0 alpha:1.0] alpha:0.20 radius:220 at:CGPointMake(0.10, 0.85)];

    // ── Scrollable content area ──
    _scrollView = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    _scrollView.backgroundColor = UIColor.clearColor;
    _scrollView.showsVerticalScrollIndicator = NO;
    _scrollView.alwaysBounceVertical = YES;
    [self.view addSubview:_scrollView];

    // ── Top clock card (glass) ──
    _clockCard = [[GlassPanelView alloc] initWithCornerRadius:44
                                                blurStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    _clockCard.alpha = 0.92;
    [_scrollView addSubview:_clockCard];

    _clockLabel = [[UILabel alloc] init];
    _clockLabel.textColor = UIColor.whiteColor;
    _clockLabel.font = [UIFont systemFontOfSize:80 weight:UIFontWeightLight];
    _clockLabel.textAlignment = NSTextAlignmentCenter;
    _clockLabel.shadowColor = UIColor.blackColor;
    _clockLabel.shadowOffset = CGSizeMake(0, 2);
    [_clockCard addSubview:_clockLabel];

    _dateLabel = [[UILabel alloc] init];
    _dateLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.75];
    _dateLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightRegular];
    _dateLabel.textAlignment = NSTextAlignmentCenter;
    _dateLabel.shadowColor = UIColor.blackColor;
    _dateLabel.shadowOffset = CGSizeMake(0, 1);
    [_clockCard addSubview:_dateLabel];

    // ── Search card (glass) ──
    _searchCard = [[GlassPanelView alloc] initWithCornerRadius:22
                                                 blurStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    _searchCard.alpha = 0.90;
    [_scrollView addSubview:_searchCard];

    _searchIconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"magnifyingglass"]];
    _searchIconView.tintColor = [UIColor colorWithWhite:1.0 alpha:0.85];
    _searchIconView.contentMode = UIViewContentModeScaleAspectFit;
    [_searchCard addSubview:_searchIconView];

    _searchTextView = [[UILabel alloc] init];
    _searchTextView.text = @"Search";
    _searchTextView.textColor = [UIColor colorWithWhite:1.0 alpha:0.85];
    _searchTextView.font = [UIFont systemFontOfSize:20 weight:UIFontWeightRegular];
    [_searchCard addSubview:_searchTextView];

    // ── Bento-grid app tiles ──
    NSArray *tileSpecs = @[
        @{@"icon": @"calendar", @"title": @"Calendar", @"w": @(2), @"h": @(1)},
        @{@"icon": @"camera", @"title": @"Camera", @"w": @(1), @"h": @(1)},
        @{@"icon": @"photos", @"title": @"Photos", @"w": @(1), @"h": @(1)},
        @{@"icon": @"message", @"title": @"Messages", @"w": @(1), @"h": @(2)},
        @{@"icon": @"phone", @"title": @"Phone", @"w": @(1), @"h": @(1)},
        @{@"icon": @"safari", @"title": @"Safari", @"w": @(1), @"h": @(1)},
        @{@"icon": @"music.note", @"title": @"Music", @"w": @(1), @"h": @(1)},
        @{@"icon": @"gearshape", @"title": @"Settings", @"w": @(1), @"h": @(1)},
        @{@"icon": @"map", @"title": @"Maps", @"w": @(1), @"h": @(1)},
        @{@"icon": @"clock", @"title": @"Clock", @"w": @(1), @"h": @(1)},
        @{@"icon": @"note", @"title": @"Notes", @"w": @(1), @"h": @(1)},
        @{@"icon": @"tv", @"title": @"TV", @"w": @(1), @"h": @(1)},
    ];

    for (NSDictionary *spec in tileSpecs) {
        AppTileView *tile = [[AppTileView alloc] initWithIconName:spec[@"icon"]
                                                            title:spec[@"title"]];
        [_scrollView addSubview:tile];
    }

    // ── Bottom dock (glass) ──
    _dockView = [[GlassPanelView alloc] initWithCornerRadius:30
                                               blurStyle:UIBlurEffectStyleSystemMaterial];
    _dockView.alpha = 0.88;
    [_scrollView addSubview:_dockView];

    NSString *dockIcons[] = {@"phone.fill", @"safari.fill", @"message.fill"};
    for (NSInteger i = 0; i < 3; i++) {
        AppTileView *dt = [[AppTileView alloc] initWithIconName:dockIcons[i] title:@""];
        [_dockView addSubview:dt];
    }

    [self layoutContent];

    // ── Clock ticker ──
    [self updateClock];
    _clockTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                   target:self
                                                 selector:@selector(updateClock)
                                                 userInfo:nil
                                                  repeats:YES];

    // ── Floating blob animation ──
    _displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(animateBlobs)];
    [_displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)addBlobWithColor:(UIColor *)color alpha:(CGFloat)alpha radius:(CGFloat)radius at:(CGPoint)relative {
    CGRect bounds = self.view.bounds;
    CGFloat diameter = radius * 2;
    CGRect frame = CGRectMake(relative.x * bounds.size.width - diameter / 2,
                              relative.y * bounds.size.height - diameter / 2,
                              diameter, diameter);
    BlobView *blob = [[BlobView alloc] initWithColor:color
                                              alpha:alpha
                                       cornerRadius:diameter / 2
                                            blurStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    blob.frame = frame;
    [self.view insertSubview:blob belowSubview:_scrollView];
    [_blobs addObject:blob];
}

- (void)layoutContent {
    if (_layoutDone) {
        // Only rebuild tile positions when the header height actually changes;
        // otherwise we'd keep re-laying-out on every layoutSubviews pass.
        return;
    }
    _layoutDone = YES;

    CGRect bounds = self.view.bounds;
    _gradientLayer.frame = bounds;
    _scrollView.frame = bounds;

    CGFloat margin = 20;
    CGFloat gap = 20;
    CGFloat clockH = 130;

    // Clock card: full width at top.
    _clockCard.frame = CGRectMake(margin, 50, bounds.size.width - margin * 2, clockH);
    _clockLabel.frame = CGRectMake(0, 8, _clockCard.bounds.size.width, 92);
    _dateLabel.frame = CGRectMake(0, 96, _clockCard.bounds.size.width, 26);

    // Search card below clock.
    _searchCard.frame = CGRectMake(margin,
                                   _clockCard.frame.origin.y + _clockCard.frame.size.height + gap,
                                   bounds.size.width - margin * 2, 66);
    _searchIconView.frame = CGRectMake(20, 16, 34, 34);
    _searchTextView.frame = CGRectMake(64, 16,
                                       _searchCard.bounds.size.width - 84, 34);

    // ── Bento-grid tile placement ──
    CGFloat availW = bounds.size.width - margin * 2;
    CGFloat tileSize = MAX(90.0, (availW - gap * 2) / 3.0);

    CGFloat colX[3];
    colX[0] = margin;
    colX[1] = margin + tileSize + gap;
    colX[2] = margin + (tileSize + gap) * 2;

    CGFloat nextY[3] = {0, 0, 0};
    CGFloat headerBottom = _searchCard.frame.origin.y + _searchCard.frame.size.height + gap;

    NSUInteger tileIndex = 0;
    NSArray *tileSpecs = @[
        @{@"icon": @"calendar", @"title": @"Calendar", @"w": @(2), @"h": @(1)},
        @{@"icon": @"camera", @"title": @"Camera", @"w": @(1), @"h": @(1)},
        @{@"icon": @"photos", @"title": @"Photos", @"w": @(1), @"h": @(1)},
        @{@"icon": @"message", @"title": @"Messages", @"w": @(1), @"h": @(2)},
        @{@"icon": @"phone", @"title": @"Phone", @"w": @(1), @"h": @(1)},
        @{@"icon": @"safari", @"title": @"Safari", @"w": @(1), @"h": @(1)},
        @{@"icon": @"music.note", @"title": @"Music", @"w": @(1), @"h": @(1)},
        @{@"icon": @"gearshape", @"title": @"Settings", @"w": @(1), @"h": @(1)},
        @{@"icon": @"map", @"title": @"Maps", @"w": @(1), @"h": @(1)},
        @{@"icon": @"clock", @"title": @"Clock", @"w": @(1), @"h": @(1)},
        @{@"icon": @"note", @"title": @"Notes", @"w": @(1), @"h": @(1)},
        @{@"icon": @"tv", @"title": @"TV", @"w": @(1), @"h": @(1)},
    ];

    for (NSDictionary *spec in tileSpecs) {
        NSInteger wCols = [spec[@"w"] integerValue];
        NSInteger hRows = [spec[@"h"] integerValue];
        CGFloat tw = tileSize * wCols + gap * (wCols - 1);
        CGFloat th = tileSize * hRows + gap * (hRows - 1);

        // Pick the column whose cursor is highest.
        NSInteger bestCol = 0;
        for (NSInteger c = 1; c < 3; c++) {
            if (nextY[c] < nextY[bestCol]) bestCol = c;
        }

        CGFloat x = colX[bestCol];
        CGFloat y = headerBottom + nextY[bestCol];

        UIView *tile = _scrollView.subviews[tileIndex];
        tile.frame = CGRectMake(x, y, tw, th);

        nextY[bestCol] += th + gap;
        tileIndex++;
    }

    // ── Bottom dock ──
    CGFloat dockH = 130;
    _dockView.frame = CGRectMake(margin,
                                 bounds.size.height - dockH - 30,
                                 bounds.size.width - margin * 2, dockH);
    for (NSInteger i = 0; i < _dockView.subviews.count; i++) {
        UIView *dt = _dockView.subviews[i];
        dt.frame = CGRectMake(margin + i * (110),
                              (dockH - 90) / 2.0, 90, 90);
    }

    // ── Total scrollable content ──
    CGFloat maxBottom = 0;
    for (UIView *v in _scrollView.subviews) {
        maxBottom = MAX(maxBottom, v.frame.origin.y + v.frame.size.height);
    }
    _scrollView.contentSize = CGSizeMake(bounds.size.width, maxBottom + 80);
}

- (void)updateClock {
    NSDateFormatter *timeFmt = [[NSDateFormatter alloc] init];
    timeFmt.dateFormat = @"HH:mm";
    _clockLabel.text = [timeFmt stringFromDate:[NSDate date]];

    NSDateFormatter *dateFmt = [[NSDateFormatter alloc] init];
    dateFmt.dateFormat = @"EEEE, MMM d";
    _dateLabel.text = [[dateFmt stringFromDate:[NSDate date]] capitalizedString];
}

- (void)dealloc {
    [_displayLink invalidate];
    _displayLink = nil;
    [_clockTimer invalidate];
    _clockTimer = nil;
    [_blobs removeAllObjects];
    [super dealloc];
}

- (void)animateBlobs {
    if (!_blobs || !_displayLink || _displayLink.isPaused) return;
    _blobTime += 0.012f;
    for (NSInteger i = 0; i < _blobs.count; i++) {
        BlobView *blob = _blobs[i];
        if (!blob) continue;
        CGFloat dx = sinf(_blobTime + i) * 40.0f;
        CGFloat dy = cosf(_blobTime * 0.7f + i * 1.3f) * 30.0f;
        CGFloat scale = 1.0f + sinf(_blobTime + i * 2.0f) * 0.06f;
        CATransform3D t = CATransform3DIdentity;
        t = CATransform3DTranslate(t, dx, dy, 0);
        t = CATransform3DScale(t, scale, scale, 1);
        blob.transform = CATransform3DGetAffineTransform(t);
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layoutContent];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

@end
