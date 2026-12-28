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
    GlassPanelView *_clockCard;
    GlassPanelView *_searchCard;
    GlassPanelView *_dockView;
    UIImageView *_searchIconView;
    UILabel *_searchTextView;
    BOOL _layoutDone;
    BOOL _isIPad;
}
@end

@implementation LiquidGlassViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    _layoutDone = NO;
    _isIPad = ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad);

    // ── Background: soft pastel gradient with depth ──
    _gradientLayer = [CAGradientLayer layer];
    _gradientLayer.colors = @[
        (id)[UIColor colorWithRed:0.05 green:0.15 blue:0.40 alpha:0.18].CGColor,
        (id)[UIColor colorWithRed:0.70 green:0.15 blue:0.50 alpha:0.14].CGColor,
        (id)[UIColor colorWithRed:0.05 green:0.60 blue:0.60 alpha:0.12].CGColor,
        (id)[UIColor colorWithRed:0.90 green:0.75 blue:0.15 alpha:0.16].CGColor
    ];
    _gradientLayer.startPoint = CGPointMake(0.0, 0.0);
    _gradientLayer.endPoint = CGPointMake(1.0, 1.0);
    _gradientLayer.locations = @[@(0.0), @(0.33), @(0.66), @(1.0)];
    [self.view.layer insertSublayer:_gradientLayer atIndex:0];

    // ── Scrollable content area ──
    _scrollView = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    _scrollView.backgroundColor = UIColor.clearColor;
    _scrollView.showsVerticalScrollIndicator = NO;
    _scrollView.alwaysBounceVertical = YES;
    _scrollView.decelerationRate = UIScrollViewDecelerationRateFast;
    [self.view addSubview:_scrollView];

    // ── Top clock card (glass) ──
    _clockCard = [[GlassPanelView alloc] initWithCornerRadius:_isIPad ? 56 : 44
                                                blurStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    _clockCard.alpha = 0.94;
    [_scrollView addSubview:_clockCard];

    _clockLabel = [[UILabel alloc] init];
    _clockLabel.textColor = UIColor.whiteColor;
    _clockLabel.font = [UIFont systemFontOfSize:_isIPad ? 100 : 80 weight:UIFontWeightLight];
    _clockLabel.textAlignment = NSTextAlignmentCenter;
    _clockLabel.shadowColor = UIColor.blackColor;
    _clockLabel.shadowOffset = CGSizeMake(0, 2);
    [_clockCard addSubview:_clockLabel];

    _dateLabel = [[UILabel alloc] init];
    _dateLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.80];
    _dateLabel.font = [UIFont systemFontOfSize:_isIPad ? 24 : 18 weight:UIFontWeightRegular];
    _dateLabel.textAlignment = NSTextAlignmentCenter;
    _dateLabel.shadowColor = UIColor.blackColor;
    _dateLabel.shadowOffset = CGSizeMake(0, 1);
    [_clockCard addSubview:_dateLabel];

    // ── Search card (glass) ──
    _searchCard = [[GlassPanelView alloc] initWithCornerRadius:_isIPad ? 28 : 22
                                                 blurStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    _searchCard.alpha = 0.92;
    [_scrollView addSubview:_searchCard];

    _searchIconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"magnifyingglass"]];
    _searchIconView.tintColor = [UIColor colorWithWhite:1.0 alpha:0.85];
    _searchIconView.contentMode = UIViewContentModeScaleAspectFit;
    [_searchCard addSubview:_searchIconView];

    _searchTextView = [[UILabel alloc] init];
    _searchTextView.text = @"Search";
    _searchTextView.textColor = [UIColor colorWithWhite:1.0 alpha:0.85];
    _searchTextView.font = [UIFont systemFontOfSize:_isIPad ? 24 : 20 weight:UIFontWeightRegular];
    [_searchCard addSubview:_searchTextView];

    // ── Bento-grid app tiles with URL schemes ──
    NSArray *tileSpecs = @[
        @{@"icon": @"calendar", @"title": @"Calendar", @"scheme": @"calshow://", @"w": @(_isIPad ? 3 : 2), @"h": @(1)},
        @{@"icon": @"camera", @"title": @"Camera", @"scheme": @"camera://", @"w": @(1), @"h": @(1)},
        @{@"icon": @"photos", @"title": @"Photos", @"scheme": @"photos-redirect://", @"w": @(1), @"h": @(1)},
        @{@"icon": @"message", @"title": @"Messages", @"scheme": @"sms:", @"w": @(1), @"h": @(_isIPad ? 1 : 2)},
        @{@"icon": @"phone", @"title": @"Phone", @"scheme": @"tel:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"safari", @"title": @"Safari", @"scheme": @"safari-https://", @"w": @(1), @"h": @(1)},
        @{@"icon": @"music.note", @"title": @"Music", @"scheme": @"music:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"gearshape", @"title": @"Settings", @"scheme": @"App-prefs:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"map", @"title": @"Maps", @"scheme": @"maps:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"clock", @"title": @"Clock", @"scheme": @"clock:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"note", @"title": @"Notes", @"scheme": @"mobilenotes:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"tv", @"title": @"TV", @"scheme": @"tv:", @"w": @(1), @"h": @(1)},
    ];

    for (NSDictionary *spec in tileSpecs) {
        AppTileView *tile = [[AppTileView alloc] initWithIconName:spec[@"icon"]
                                                            title:spec[@"title"]
                                                       urlScheme:spec[@"scheme"]];
        [_scrollView addSubview:tile];
    }

    // ── Bottom dock (glass) ──
    _dockView = [[GlassPanelView alloc] initWithCornerRadius:_isIPad ? 36 : 30
                                               blurStyle:UIBlurEffectStyleSystemMaterial];
    _dockView.alpha = 0.90;
    [_scrollView addSubview:_dockView];

    NSString *dockIcons[] = {@"phone.fill", @"safari.fill", @"message.fill"};
    for (NSInteger i = 0; i < 3; i++) {
        AppTileView *dt = [[AppTileView alloc] initWithIconName:dockIcons[i] title:@"" urlScheme:@""];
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
}

- (void)dealloc {
    [_clockTimer invalidate];
    _clockTimer = nil;
    [super dealloc];
}

- (void)layoutContent {
    if (_layoutDone) {
        return;
    }
    _layoutDone = YES;

    CGRect bounds = self.view.bounds;
    _gradientLayer.frame = bounds;
    _scrollView.frame = bounds;

    CGFloat margin = _isIPad ? 40 : 20;
    CGFloat gap = _isIPad ? 30 : 20;
    CGFloat clockH = _isIPad ? 180 : 130;

    // Clock card: full width at top.
    _clockCard.frame = CGRectMake(margin, 50, bounds.size.width - margin * 2, clockH);
    _clockLabel.frame = CGRectMake(0, 12, _clockCard.bounds.size.width, _isIPad ? 110 : 92);
    _dateLabel.frame = CGRectMake(0, _isIPad ? 116 : 96, _clockCard.bounds.size.width, _isIPad ? 34 : 26);

    // Search card below clock.
    _searchCard.frame = CGRectMake(margin,
                                   _clockCard.frame.origin.y + _clockCard.frame.size.height + gap,
                                   bounds.size.width - margin * 2, _isIPad ? 80 : 66);
    _searchIconView.frame = CGRectMake(24, 22, _isIPad ? 44 : 34, _isIPad ? 44 : 34);
    _searchTextView.frame = CGRectMake(_isIPad ? 82 : 64, 20,
                                       _searchCard.bounds.size.width - (_isIPad ? 106 : 84),
                                       _isIPad ? 44 : 34);

    // ── Bento-grid tile placement ──
    CGFloat availW = bounds.size.width - margin * 2;
    NSInteger colCount = _isIPad ? 4 : 3;
    CGFloat tileSize = MAX(120.0, (availW - gap * (colCount - 1)) / colCount);

    CGFloat colX[4];
    for (NSInteger c = 0; c < colCount; c++) {
        colX[c] = margin + c * (tileSize + gap);
    }

    CGFloat nextY[4] = {0, 0, 0, 0};
    CGFloat headerBottom = _searchCard.frame.origin.y + _searchCard.frame.size.height + gap;

    NSUInteger tileIndex = 0;
    NSArray *tileSpecs = @[
        @{@"icon": @"calendar", @"title": @"Calendar", @"scheme": @"calshow://", @"w": @(_isIPad ? 3 : 2), @"h": @(1)},
        @{@"icon": @"camera", @"title": @"Camera", @"scheme": @"camera://", @"w": @(1), @"h": @(1)},
        @{@"icon": @"photos", @"title": @"Photos", @"scheme": @"photos-redirect://", @"w": @(1), @"h": @(1)},
        @{@"icon": @"message", @"title": @"Messages", @"scheme": @"sms:", @"w": @(1), @"h": @(_isIPad ? 1 : 2)},
        @{@"icon": @"phone", @"title": @"Phone", @"scheme": @"tel:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"safari", @"title": @"Safari", @"scheme": @"safari-https://", @"w": @(1), @"h": @(1)},
        @{@"icon": @"music.note", @"title": @"Music", @"scheme": @"music:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"gearshape", @"title": @"Settings", @"scheme": @"App-prefs:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"map", @"title": @"Maps", @"scheme": @"maps:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"clock", @"title": @"Clock", @"scheme": @"clock:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"note", @"title": @"Notes", @"scheme": @"mobilenotes:", @"w": @(1), @"h": @(1)},
        @{@"icon": @"tv", @"title": @"TV", @"scheme": @"tv:", @"w": @(1), @"h": @(1)},
    ];

    for (NSDictionary *spec in tileSpecs) {
        NSInteger wCols = [spec[@"w"] integerValue];
        NSInteger hRows = [spec[@"h"] integerValue];
        CGFloat tw = tileSize * wCols + gap * (wCols - 1);
        CGFloat th = tileSize * hRows + gap * (hRows - 1);

        NSInteger bestCol = 0;
        for (NSInteger c = 1; c < colCount; c++) {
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
    CGFloat dockH = _isIPad ? 160 : 130;
    _dockView.frame = CGRectMake(margin,
                                 bounds.size.height - dockH - 40,
                                 bounds.size.width - margin * 2, dockH);
    for (NSInteger i = 0; i < _dockView.subviews.count; i++) {
        UIView *dt = _dockView.subviews[i];
        CGFloat dtSize = _isIPad ? 100 : 90;
        dt.frame = CGRectMake(margin + i * (_isIPad ? 140 : 110),
                              (dockH - dtSize) / 2.0, dtSize, dtSize);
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

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (BOOL)shouldAutorotate {
    return YES;
}

@end
